cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: Jolt Physics 5.7.0 (MIT), unmodified, in jolt/ (its download and checksum are in VERSION.txt).
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link.
#  - JPH_* defines change the layout of Jolt's classes: our own code gets the same ones through ext_third_party.
# =============================================================================

add_library(ext_third_party INTERFACE)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}/jolt")
target_compile_definitions(ext_third_party INTERFACE
  JPH_CROSS_PLATFORM_DETERMINISTIC  # the same results on every platform
  JPH_OBJECT_LAYER_BITS=64          # 30 layer bits and 30 mask bits per body
  JPH=JPH_gmjolt)                   # another extension's Jolt can't clash on iOS

# Processor features. x64: SSE4.2 and popcnt, in every PC since 2009 (jolt_get_version() is "" without them). ARM64: NEON
if(APPLE)
  # Two slices: only the Intel one gets the switches
  target_compile_options(ext_third_party INTERFACE "SHELL:-Xarch_x86_64 -msse4.2" "SHELL:-Xarch_x86_64 -mpopcnt")
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "AMD64|x86_64|amd64" OR ANDROID_ABI STREQUAL "x86_64")
  if(GMJOLT_SIMD STREQUAL "AVX2") # only to measure the difference
    if(MSVC)
      target_compile_options(ext_third_party INTERFACE /arch:AVX2)
      target_compile_definitions(ext_third_party INTERFACE JPH_USE_SSE4_1 JPH_USE_SSE4_2 JPH_USE_AVX JPH_USE_AVX2 JPH_USE_LZCNT JPH_USE_TZCNT JPH_USE_F16C)
    else()
      target_compile_options(ext_third_party INTERFACE -mavx2 -mbmi -mpopcnt -mlzcnt -mf16c)
    endif()
  elseif(GMJOLT_SIMD STREQUAL "SSE2") # only to measure the difference
  elseif(MSVC)
    target_compile_definitions(ext_third_party INTERFACE JPH_USE_SSE4_1 JPH_USE_SSE4_2)
  else()
    target_compile_options(ext_third_party INTERFACE -msse4.2 -mpopcnt)
  endif()
endif()
# No fused multiply-add, no other shortcuts: the same bits on Intel, ARM and WebAssembly
if(MSVC)
  target_compile_options(ext_third_party INTERFACE /fp:precise /bigobj)
else()
  target_compile_options(ext_third_party INTERFACE -ffp-contract=off)
endif()
find_package(Threads)
if(Threads_FOUND)
  target_link_libraries(ext_third_party INTERFACE Threads::Threads)
endif()

file(GLOB_RECURSE JOLT_SRCS CONFIGURE_DEPENDS "${CMAKE_CURRENT_LIST_DIR}/jolt/Jolt/*.cpp")
add_library(tp_jolt OBJECT ${JOLT_SRCS})
set_target_properties(tp_jolt PROPERTIES POSITION_INDEPENDENT_CODE ON CXX_STANDARD 17 CXX_VISIBILITY_PRESET hidden VISIBILITY_INLINES_HIDDEN ON)
target_link_libraries(tp_jolt PRIVATE ext_third_party)
if(MSVC)
  target_compile_options(tp_jolt PRIVATE /W0 /O2)
else()
  target_compile_options(tp_jolt PRIVATE -w -O3 -fno-exceptions) # with RTTI: our listeners derive from its classes
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_jolt>)
