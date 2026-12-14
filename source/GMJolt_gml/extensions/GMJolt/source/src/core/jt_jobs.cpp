// Threads: Jolt's jobs run on GMJobs' workers when the game has that extension, else on threads of our own. The thread that
// steps the world always works too. Results don't depend on any of this.
#include "jt_core.h"

#include <Jolt/Core/FixedSizeFreeList.h>
#include <Jolt/Core/JobSystemSingleThreaded.h>
#include <Jolt/Core/JobSystemWithBarrier.h>
#include <Jolt/Core/TempAllocator.h>
#include <Jolt/Physics/PhysicsSettings.h>

#if !defined(__EMSCRIPTEN__)
#define GMJOLT_THREADS 1
#include <atomic>
#include <condition_variable>
#include <thread>
#include "gmjobs.h"
#endif

namespace gmjolt
{
static int gWanted = -1; // jolt_set_threads

TempAllocator* scratch()
{
    static TempAllocatorImplWithMallocFallback* a = new TempAllocatorImplWithMallocFallback(
#if defined(__EMSCRIPTEN__)
        4 * 1024 * 1024
#else
        16 * 1024 * 1024
#endif
    );
    return a;
}

static JobSystem* alone()
{
    static JobSystemSingleThreaded* jobs = new JobSystemSingleThreaded(cMaxPhysicsJobs);
    return jobs;
}

#if GMJOLT_THREADS

static const gmjobs_table* gmjobs()
{
    static const gmjobs_table* table = nullptr;
    static int wait = 0;
    if (table == nullptr && wait-- <= 0)
    {
        wait = 300; // it may be loaded later
        table = gmjobs_api();
    }
    return table;
}

static void breathe()
{
#if defined(JPH_CPU_X86)
    _mm_pause();
#elif defined(JPH_CPU_ARM) && !defined(_MSC_VER)
    __asm__ __volatile__("yield");
#endif
}

class Jobs final : public JobSystemWithBarrier
{
public:
    Jobs() : JobSystemWithBarrier(cMaxPhysicsBarriers)
    {
        mFree.Init(cMaxPhysicsJobs, cMaxPhysicsJobs);
        mQueue.resize(cRing);
    }
    ~Jobs() override { stop(); }

    int GetMaxConcurrency() const override { return mThreads; }
    JobHandle CreateJob(const char* name, ColorArg color, const JobFunction& function, uint32 dependencies) override
    {
        Job* job = newJob(name, color, function, dependencies);
        JobHandle handle(job);
        if (dependencies == 0)
            QueueJob(job);
        return handle;
    }
    void CreateJobs(const char* name, ColorArg color, const JobFunction& function, JobHandle* out, uint32 count, uint32 dependencies) override
    {
        for (uint32 i = 0; i < count; i++)
            out[i] = JobHandle(newJob(name, color, function, dependencies));
        if (dependencies == 0)
            for (uint32 i = 0; i < count; i++)
                QueueJob(out[i].GetPtr());
    }

    // threads: with the one that calls
    void begin(int threads)
    {
        mThreads = threads;
        const int helpers = threads - 1;
        if (mActive.load() || helpers <= 0)
            return;
        {
            std::lock_guard<std::mutex> lock(mMutex);
            mActive = true;
            mRound++;
            mRoom = helpers;
        }
        const gmjobs_table* g = gmjobs();
        if (g != nullptr && g->worker_count() > 0)
        {
            if (!mOut.exchange(true)) // the helpers of the last step may still be leaving
            {
                gmjobs_desc d = GMJOBS_DESC_INIT;
                d.priority = GMJOBS_HIGH;
                d.name = "GMJolt";
                d.user = this;
                d.step = [](gmjobs_ctx* ctx, void* user) -> gmjobs_step {
                    Jobs* me = static_cast<Jobs*>(user);
                    if (me->mSent.exchange(true))
                        return GMJOBS_DONE;
                    gmjobs_table_()->parallel(ctx, static_cast<std::uint32_t>(std::max(1, me->mThreads - 1)), [](gmjobs_ctx*, std::uint32_t, void* u) { static_cast<Jobs*>(u)->help(); });
                    return GMJOBS_PARALLEL;
                };
                d.finish = [](gmjobs_id, int, void* user) { static_cast<Jobs*>(user)->mOut = false; };
                mSent = false;
                mJob = g->submit(&d);
                if (mJob == 0)
                    mOut = false;
            }
            return;
        }
        while (static_cast<int>(mOwn.size()) < helpers)
            mOwn.emplace_back([this] { live(); });
        mWake.notify_all();
    }
    void end()
    {
        if (!mActive.load())
            return;
        {
            std::lock_guard<std::mutex> lock(mMutex);
            mActive = false;
        }
        mWake.notify_all();
    }
    void stop()
    {
        end();
        if (mOut.load() && mJob != 0)
            if (const gmjobs_table* g = gmjobs())
                g->wait(mJob, 2000);
        {
            std::lock_guard<std::mutex> lock(mMutex);
            mQuit = true;
        }
        mWake.notify_all();
        for (std::thread& t : mOwn)
            t.join();
        mOwn.clear();
        mQuit = false;
    }

protected:
    void QueueJob(Job* job) override
    {
        Job* one[1] = {job};
        QueueJobs(one, 1);
    }
    void QueueJobs(Job** jobs, uint count) override
    {
        {
            std::lock_guard<std::mutex> lock(mMutex);
            for (uint i = 0; i < count; i++)
            {
                jobs[i]->AddRef();
                mQueue[(mHead + mCount.load(std::memory_order_relaxed)) & (cRing - 1)] = jobs[i]; // never full: there are fewer jobs than places
                mCount.fetch_add(1, std::memory_order_relaxed);
            }
        }
        if (mSleeping.load() > 0)
        {
            if (count > 1) mWake.notify_all();
            else mWake.notify_one();
        }
    }
    void FreeJob(Job* job) override { mFree.DestructObject(job); }

private:
    Job* newJob(const char* name, ColorArg color, const JobFunction& function, uint32 dependencies)
    {
        uint32 index;
        while ((index = mFree.ConstructObject(name, color, this, function, dependencies)) == Free::cInvalidObjectIndex)
            runOne(); // all are in use: make room
        return &mFree.Get(index);
    }
    static const gmjobs_table* gmjobs_table_() { return gmjobs(); }
    static constexpr uint32 cRing = 2 * cMaxPhysicsJobs;
    static_assert((cRing & (cRing - 1)) == 0);
    using Free = FixedSizeFreeList<Job>;

    Job* pop()
    {
        if (mCount.load(std::memory_order_relaxed) == 0)
            return nullptr;
        std::lock_guard<std::mutex> lock(mMutex);
        if (mCount.load(std::memory_order_relaxed) == 0)
            return nullptr;
        Job* job = mQueue[mHead];
        mHead = (mHead + 1) & (cRing - 1);
        mCount.fetch_sub(1, std::memory_order_relaxed);
        return job;
    }
    bool runOne()
    {
        Job* job = pop();
        if (job == nullptr)
            return false;
        job->Execute();
        job->Release();
        return true;
    }
    void help() // until the step is over
    {
        while (mActive.load())
        {
            if (runOne())
                continue;
            bool found = false;
            for (int i = 0; i < 2000 && !found && mActive.load(std::memory_order_relaxed); i++)
            {
                breathe();
                found = mCount.load(std::memory_order_relaxed) != 0;
            }
            if (found)
                continue;
            std::unique_lock<std::mutex> lock(mMutex);
            mSleeping++;
            mWake.wait(lock, [this] { return !mActive.load() || mCount.load(std::memory_order_relaxed) != 0; });
            mSleeping--;
        }
    }
    void live() // a thread of our own
    {
        std::uint64_t seen = 0;
        for (;;)
        {
            {
                std::unique_lock<std::mutex> lock(mMutex);
                mWake.wait(lock, [&] { return mQuit || (mActive.load() && mRound != seen && mRoom > 0); });
                if (mQuit)
                    return;
                seen = mRound;
                mRoom--;
            }
            help();
        }
    }

    Free mFree;
    std::mutex mMutex;
    std::condition_variable mWake;
    std::vector<Job*> mQueue;
    uint32 mHead = 0;
    std::atomic<uint32> mCount{0};
    std::atomic<int> mSleeping{0};
    std::atomic<bool> mActive{false}, mOut{false}, mSent{false};
    bool mQuit = false;
    std::uint64_t mRound = 0;
    int mRoom = 0, mThreads = 1;
    gmjobs_id mJob = 0;
    std::vector<std::thread> mOwn;
};

static Jobs* gJobs = nullptr;

static int most()
{
    static const int cores = std::max(1, static_cast<int>(std::thread::hardware_concurrency()));
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    return std::max(1, std::min(cores / 2, 4)); // the fast cores
#else
    return std::max(1, std::min(cores - 1, 8));
#endif
}
int threadsNow()
{
    if (gWanted > 0)
        return gWanted;
    const gmjobs_table* g = gmjobs();
    return g != nullptr && g->worker_count() > 0 ? std::min(most(), g->worker_count() + 1) : most();
}
void setThreads(int n) { gWanted = n; }

JobSystem* jobsFor(World* w, int work)
{
    int threads = threadsNow();
    if (gWanted < 0 && work < 100) // not worth waking anybody
        threads = 1;
    w->stepThreads = threads;
    if (threads <= 1)
        return alone();
    if (gJobs == nullptr)
        gJobs = new Jobs();
    gJobs->begin(threads);
    return gJobs;
}
void jobsDone()
{
    if (gJobs != nullptr)
        gJobs->end();
}
void jobsShutdown()
{
    delete gJobs;
    gJobs = nullptr;
}

#else // browsers: one thread

int threadsNow() { return 1; }
void setThreads(int n) { gWanted = n; }
JobSystem* jobsFor(World* w, int)
{
    w->stepThreads = 1;
    return alone();
}
void jobsDone() {}
void jobsShutdown() {}

#endif
} // namespace gmjolt
