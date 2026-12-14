// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMJoltInternal_ios.h"
#import "native/GMJoltInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMJoltInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMJoltInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__jolt_get_version
{
    return __EXT_NATIVE__jolt_get_version();
}
- (double)__EXT_NATIVE__jolt_last_error_code
{
    return __EXT_NATIVE__jolt_last_error_code();
}
- (char*)__EXT_NATIVE__jolt_last_error
{
    return __EXT_NATIVE__jolt_last_error();
}
- (double)__EXT_NATIVE__jolt_is_valid:(double)handle
{
    return __EXT_NATIVE__jolt_is_valid(handle);
}
- (double)__EXT_NATIVE__jolt_handle_kind:(double)handle
{
    return __EXT_NATIVE__jolt_handle_kind(handle);
}
- (double)__EXT_NATIVE__jolt_destroy_all
{
    return __EXT_NATIVE__jolt_destroy_all();
}
- (double)__EXT_NATIVE__jolt_set_units:(double)units_per_metre
{
    return __EXT_NATIVE__jolt_set_units(units_per_metre);
}
- (double)__EXT_NATIVE__jolt_get_units
{
    return __EXT_NATIVE__jolt_get_units();
}
- (double)__EXT_NATIVE__jolt_set_threads:(double)threads
{
    return __EXT_NATIVE__jolt_set_threads(threads);
}
- (double)__EXT_NATIVE__jolt_get_threads
{
    return __EXT_NATIVE__jolt_get_threads();
}
- (double)__EXT_NATIVE__jolt_world_create:(double)gravity_x arg1:(double)gravity_y arg2:(double)gravity_z
{
    return __EXT_NATIVE__jolt_world_create(gravity_x, gravity_y, gravity_z);
}
- (double)__EXT_NATIVE__jolt_world_create_def:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_world_create_def(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_destroy:(double)world
{
    return __EXT_NATIVE__jolt_world_destroy(world);
}
- (double)__EXT_NATIVE__jolt_world_get:(double)world arg1:(double)param
{
    return __EXT_NATIVE__jolt_world_get(world, param);
}
- (double)__EXT_NATIVE__jolt_world_set:(double)world arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_world_set(world, param, value);
}
- (double)__EXT_NATIVE__jolt_world_update:(double)world arg1:(double)seconds
{
    return __EXT_NATIVE__jolt_world_update(world, seconds);
}
- (double)__EXT_NATIVE__jolt_world_update_begin:(double)world arg1:(double)seconds
{
    return __EXT_NATIVE__jolt_world_update_begin(world, seconds);
}
- (double)__EXT_NATIVE__jolt_world_update_step:(double)world
{
    return __EXT_NATIVE__jolt_world_update_step(world);
}
- (double)__EXT_NATIVE__jolt_world_step:(double)world arg1:(double)seconds
{
    return __EXT_NATIVE__jolt_world_step(world, seconds);
}
- (double)__EXT_NATIVE__jolt_world_optimize:(double)world
{
    return __EXT_NATIVE__jolt_world_optimize(world);
}
- (double)__EXT_NATIVE__jolt_world_write_matrices:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_world_write_matrices(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_count_moved:(double)world
{
    return __EXT_NATIVE__jolt_world_count_moved(world);
}
- (double)__EXT_NATIVE__jolt_world_read_moved:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_world_read_moved(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_on_contact:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_world_on_contact(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_count_events:(double)world
{
    return __EXT_NATIVE__jolt_world_count_events(world);
}
- (double)__EXT_NATIVE__jolt_world_read_events:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_world_read_events(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_wake:(double)world arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2
{
    return __EXT_NATIVE__jolt_world_wake(world, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__jolt_world_explode:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)speed arg6:(double)lift arg7:(double)mask
{
    return __EXT_NATIVE__jolt_world_explode(world, x, y, z, radius, speed, lift, mask);
}
- (char*)__EXT_NATIVE__jolt_world_hash:(double)world
{
    return __EXT_NATIVE__jolt_world_hash(world);
}
- (double)__EXT_NATIVE__jolt_world_get_bounds:(double)world arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_world_get_bounds(world, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_world_save:(double)world
{
    return __EXT_NATIVE__jolt_world_save(world);
}
- (double)__EXT_NATIVE__jolt_world_restore:(double)world arg1:(double)state
{
    return __EXT_NATIVE__jolt_world_restore(world, state);
}
- (double)__EXT_NATIVE__jolt_state_destroy:(double)state
{
    return __EXT_NATIVE__jolt_state_destroy(state);
}
- (double)__EXT_NATIVE__jolt_state_count_bytes:(double)state
{
    return __EXT_NATIVE__jolt_state_count_bytes(state);
}
- (double)__EXT_NATIVE__jolt_state_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_state_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_state_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_state_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_create_box:(double)width arg1:(double)depth arg2:(double)height arg3:(double)corner
{
    return __EXT_NATIVE__jolt_shape_create_box(width, depth, height, corner);
}
- (double)__EXT_NATIVE__jolt_shape_create_sphere:(double)radius
{
    return __EXT_NATIVE__jolt_shape_create_sphere(radius);
}
- (double)__EXT_NATIVE__jolt_shape_create_capsule:(double)radius arg1:(double)height arg2:(double)axis
{
    return __EXT_NATIVE__jolt_shape_create_capsule(radius, height, axis);
}
- (double)__EXT_NATIVE__jolt_shape_create_tapered_capsule:(double)radius_bottom arg1:(double)radius_top arg2:(double)height arg3:(double)axis
{
    return __EXT_NATIVE__jolt_shape_create_tapered_capsule(radius_bottom, radius_top, height, axis);
}
- (double)__EXT_NATIVE__jolt_shape_create_cylinder:(double)radius arg1:(double)height arg2:(double)axis
{
    return __EXT_NATIVE__jolt_shape_create_cylinder(radius, height, axis);
}
- (double)__EXT_NATIVE__jolt_shape_create_tapered_cylinder:(double)radius_bottom arg1:(double)radius_top arg2:(double)height arg3:(double)axis
{
    return __EXT_NATIVE__jolt_shape_create_tapered_cylinder(radius_bottom, radius_top, height, axis);
}
- (double)__EXT_NATIVE__jolt_shape_create_plane:(double)nx arg1:(double)ny arg2:(double)nz arg3:(double)distance arg4:(double)size
{
    return __EXT_NATIVE__jolt_shape_create_plane(nx, ny, nz, distance, size);
}
- (double)__EXT_NATIVE__jolt_shape_create_hull:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_create_hull(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_create_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_create_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_create_heightfield:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_create_heightfield(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_create_blocks:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_create_blocks(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_heightfield_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_heightfield_set(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_heightfield_get:(double)shape arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE__jolt_shape_heightfield_get(shape, x, y);
}
- (double)__EXT_NATIVE__jolt_shape_create_compound
{
    return __EXT_NATIVE__jolt_shape_create_compound();
}
- (double)__EXT_NATIVE__jolt_shape_compound_add:(double)compound arg1:(double)shape arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)rx arg6:(double)ry arg7:(double)rz arg8:(double)user
{
    return __EXT_NATIVE__jolt_shape_compound_add(compound, shape, x, y, z, rx, ry, rz, user);
}
- (double)__EXT_NATIVE__jolt_shape_create_moved:(double)shape arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)rx arg5:(double)ry arg6:(double)rz
{
    return __EXT_NATIVE__jolt_shape_create_moved(shape, x, y, z, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_shape_create_scaled:(double)shape arg1:(double)sx arg2:(double)sy arg3:(double)sz
{
    return __EXT_NATIVE__jolt_shape_create_scaled(shape, sx, sy, sz);
}
- (double)__EXT_NATIVE__jolt_shape_create_centered:(double)shape arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_shape_create_centered(shape, x, y, z);
}
- (double)__EXT_NATIVE__jolt_shape_destroy:(double)shape
{
    return __EXT_NATIVE__jolt_shape_destroy(shape);
}
- (double)__EXT_NATIVE__jolt_shape_get:(double)shape arg1:(double)param
{
    return __EXT_NATIVE__jolt_shape_get(shape, param);
}
- (double)__EXT_NATIVE__jolt_shape_set:(double)shape arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_shape_set(shape, param, value);
}
- (double)__EXT_NATIVE__jolt_shape_get_bounds:(double)shape arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_shape_get_bounds(shape, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_count_bytes:(double)shape
{
    return __EXT_NATIVE__jolt_shape_count_bytes(shape);
}
- (double)__EXT_NATIVE__jolt_shape_write:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_write(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shape_count_vertices:(double)shape
{
    return __EXT_NATIVE__jolt_shape_count_vertices(shape);
}
- (double)__EXT_NATIVE__jolt_shape_write_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shape_write_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_create:(double)world arg1:(double)shape arg2:(double)type arg3:(double)x arg4:(double)y arg5:(double)z arg6:(double)rx arg7:(double)ry arg8:(double)rz
{
    return __EXT_NATIVE__jolt_body_create(world, shape, type, x, y, z, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_body_create_def:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_body_create_def(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_create_many:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_body_create_many(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_destroy:(double)body
{
    return __EXT_NATIVE__jolt_body_destroy(body);
}
- (double)__EXT_NATIVE__jolt_body_get:(double)body arg1:(double)param
{
    return __EXT_NATIVE__jolt_body_get(body, param);
}
- (double)__EXT_NATIVE__jolt_body_set:(double)body arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_body_set(body, param, value);
}
- (double)__EXT_NATIVE__jolt_body_get_transform:(double)body arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_transform(body, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_get_center:(double)body arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_center(body, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_get_bounds:(double)body arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_bounds(body, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_set_position:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_set_position(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_set_rotation:(double)body arg1:(double)rx arg2:(double)ry arg3:(double)rz
{
    return __EXT_NATIVE__jolt_body_set_rotation(body, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_body_set_quaternion:(double)body arg1:(double)qx arg2:(double)qy arg3:(double)qz arg4:(double)qw
{
    return __EXT_NATIVE__jolt_body_set_quaternion(body, qx, qy, qz, qw);
}
- (double)__EXT_NATIVE__jolt_body_move_to:(double)body arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)rx arg5:(double)ry arg6:(double)rz arg7:(double)seconds
{
    return __EXT_NATIVE__jolt_body_move_to(body, x, y, z, rx, ry, rz, seconds);
}
- (double)__EXT_NATIVE__jolt_body_set_velocity:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_set_velocity(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_add_velocity:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_add_velocity(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_set_turn:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_set_turn(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_get_velocity:(double)body arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_velocity(body, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_get_turn:(double)body arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_turn(body, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_get_point_velocity:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_get_point_velocity(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_impulse:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_impulse(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_impulse_at:(double)body arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)px arg5:(double)py arg6:(double)pz
{
    return __EXT_NATIVE__jolt_body_impulse_at(body, x, y, z, px, py, pz);
}
- (double)__EXT_NATIVE__jolt_body_turn_impulse:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_turn_impulse(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_force:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_force(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_force_at:(double)body arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)px arg5:(double)py arg6:(double)pz
{
    return __EXT_NATIVE__jolt_body_force_at(body, x, y, z, px, py, pz);
}
- (double)__EXT_NATIVE__jolt_body_torque:(double)body arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_body_torque(body, x, y, z);
}
- (double)__EXT_NATIVE__jolt_body_float:(double)body arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)nx arg5:(double)ny arg6:(double)nz arg7:(double)buoyancy arg8:(double)drag arg9:(double)turn_drag arg10:(double)flow_x arg11:(double)flow_y arg12:(double)flow_z arg13:(double)seconds
{
    return __EXT_NATIVE__jolt_body_float(body, x, y, z, nx, ny, nz, buoyancy, drag, turn_drag, flow_x, flow_y, flow_z, seconds);
}
- (double)__EXT_NATIVE__jolt_body_to_world:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_to_world(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_to_local:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_body_to_local(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_is_touching:(double)body arg1:(double)body_b
{
    return __EXT_NATIVE__jolt_body_is_touching(body, body_b);
}
- (double)__EXT_NATIVE__jolt_body_read_touching:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_body_read_touching(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_body_set_collision:(double)body arg1:(double)body_b arg2:(double)collide
{
    return __EXT_NATIVE__jolt_body_set_collision(body, body_b, collide);
}
- (double)__EXT_NATIVE__jolt_constraint_create_fixed:(double)a arg1:(double)b
{
    return __EXT_NATIVE__jolt_constraint_create_fixed(a, b);
}
- (double)__EXT_NATIVE__jolt_constraint_create_point:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z
{
    return __EXT_NATIVE__jolt_constraint_create_point(a, b, x, y, z);
}
- (double)__EXT_NATIVE__jolt_constraint_create_distance:(double)a arg1:(double)b arg2:(double)x1 arg3:(double)y1 arg4:(double)z1 arg5:(double)x2 arg6:(double)y2 arg7:(double)z2 arg8:(double)minimum arg9:(double)maximum
{
    return __EXT_NATIVE__jolt_constraint_create_distance(a, b, x1, y1, z1, x2, y2, z2, minimum, maximum);
}
- (double)__EXT_NATIVE__jolt_constraint_create_hinge:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)ax arg6:(double)ay arg7:(double)az arg8:(double)minimum arg9:(double)maximum
{
    return __EXT_NATIVE__jolt_constraint_create_hinge(a, b, x, y, z, ax, ay, az, minimum, maximum);
}
- (double)__EXT_NATIVE__jolt_constraint_create_slider:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)ax arg6:(double)ay arg7:(double)az arg8:(double)minimum arg9:(double)maximum
{
    return __EXT_NATIVE__jolt_constraint_create_slider(a, b, x, y, z, ax, ay, az, minimum, maximum);
}
- (double)__EXT_NATIVE__jolt_constraint_create_cone:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)ax arg6:(double)ay arg7:(double)az arg8:(double)angle
{
    return __EXT_NATIVE__jolt_constraint_create_cone(a, b, x, y, z, ax, ay, az, angle);
}
- (double)__EXT_NATIVE__jolt_constraint_create_swing_twist:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)ax arg6:(double)ay arg7:(double)az arg8:(double)swing_y arg9:(double)swing_z arg10:(double)twist_min arg11:(double)twist_max
{
    return __EXT_NATIVE__jolt_constraint_create_swing_twist(a, b, x, y, z, ax, ay, az, swing_y, swing_z, twist_min, twist_max);
}
- (double)__EXT_NATIVE__jolt_constraint_create_six_dof:(double)a arg1:(double)b arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)rx arg6:(double)ry arg7:(double)rz
{
    return __EXT_NATIVE__jolt_constraint_create_six_dof(a, b, x, y, z, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_constraint_create_pulley:(double)a arg1:(double)b arg2:(double)x1 arg3:(double)y1 arg4:(double)z1 arg5:(double)fixed_x1 arg6:(double)fixed_y1 arg7:(double)fixed_z1 arg8:(double)x2 arg9:(double)y2 arg10:(double)z2 arg11:(double)fixed_x2 arg12:(double)fixed_y2 arg13:(double)fixed_z2 arg14:(double)ratio
{
    return __EXT_NATIVE__jolt_constraint_create_pulley(a, b, x1, y1, z1, fixed_x1, fixed_y1, fixed_z1, x2, y2, z2, fixed_x2, fixed_y2, fixed_z2, ratio);
}
- (double)__EXT_NATIVE__jolt_constraint_create_gear:(double)hinge_a arg1:(double)hinge_b arg2:(double)ratio
{
    return __EXT_NATIVE__jolt_constraint_create_gear(hinge_a, hinge_b, ratio);
}
- (double)__EXT_NATIVE__jolt_constraint_create_rack:(double)hinge arg1:(double)slider arg2:(double)ratio
{
    return __EXT_NATIVE__jolt_constraint_create_rack(hinge, slider, ratio);
}
- (double)__EXT_NATIVE__jolt_constraint_create_path:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_constraint_create_path(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_constraint_destroy:(double)constraint
{
    return __EXT_NATIVE__jolt_constraint_destroy(constraint);
}
- (double)__EXT_NATIVE__jolt_constraint_get:(double)constraint arg1:(double)param
{
    return __EXT_NATIVE__jolt_constraint_get(constraint, param);
}
- (double)__EXT_NATIVE__jolt_constraint_set:(double)constraint arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_constraint_set(constraint, param, value);
}
- (double)__EXT_NATIVE__jolt_constraint_get_axis:(double)constraint arg1:(double)axis arg2:(double)param
{
    return __EXT_NATIVE__jolt_constraint_get_axis(constraint, axis, param);
}
- (double)__EXT_NATIVE__jolt_constraint_set_axis:(double)constraint arg1:(double)axis arg2:(double)param arg3:(double)value
{
    return __EXT_NATIVE__jolt_constraint_set_axis(constraint, axis, param, value);
}
- (double)__EXT_NATIVE__jolt_constraint_set_target:(double)constraint arg1:(double)rx arg2:(double)ry arg3:(double)rz
{
    return __EXT_NATIVE__jolt_constraint_set_target(constraint, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_constraint_get_position:(double)constraint arg1:(double)which arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_constraint_get_position(constraint, which, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_character_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_character_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_character_destroy:(double)character
{
    return __EXT_NATIVE__jolt_character_destroy(character);
}
- (double)__EXT_NATIVE__jolt_character_move:(double)character arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_character_move(character, x, y, z);
}
- (double)__EXT_NATIVE__jolt_character_jump:(double)character
{
    return __EXT_NATIVE__jolt_character_jump(character);
}
- (double)__EXT_NATIVE__jolt_character_cut_jump:(double)character arg1:(double)factor
{
    return __EXT_NATIVE__jolt_character_cut_jump(character, factor);
}
- (double)__EXT_NATIVE__jolt_character_push:(double)character arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_character_push(character, x, y, z);
}
- (double)__EXT_NATIVE__jolt_character_teleport:(double)character arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_character_teleport(character, x, y, z);
}
- (double)__EXT_NATIVE__jolt_character_get:(double)character arg1:(double)param
{
    return __EXT_NATIVE__jolt_character_get(character, param);
}
- (double)__EXT_NATIVE__jolt_character_set:(double)character arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_character_set(character, param, value);
}
- (double)__EXT_NATIVE__jolt_character_get_position:(double)character arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_character_get_position(character, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_character_read_contacts:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_character_read_contacts(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_vehicle_create:(double)body arg1:(double)type
{
    return __EXT_NATIVE__jolt_vehicle_create(body, type);
}
- (double)__EXT_NATIVE__jolt_vehicle_destroy:(double)vehicle
{
    return __EXT_NATIVE__jolt_vehicle_destroy(vehicle);
}
- (double)__EXT_NATIVE__jolt_vehicle_add_wheel:(double)vehicle arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)width
{
    return __EXT_NATIVE__jolt_vehicle_add_wheel(vehicle, x, y, z, radius, width);
}
- (double)__EXT_NATIVE__jolt_vehicle_get:(double)vehicle arg1:(double)param
{
    return __EXT_NATIVE__jolt_vehicle_get(vehicle, param);
}
- (double)__EXT_NATIVE__jolt_vehicle_set:(double)vehicle arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_vehicle_set(vehicle, param, value);
}
- (double)__EXT_NATIVE__jolt_vehicle_wheel_get:(double)vehicle arg1:(double)wheel arg2:(double)param
{
    return __EXT_NATIVE__jolt_vehicle_wheel_get(vehicle, wheel, param);
}
- (double)__EXT_NATIVE__jolt_vehicle_wheel_set:(double)vehicle arg1:(double)wheel arg2:(double)param arg3:(double)value
{
    return __EXT_NATIVE__jolt_vehicle_wheel_set(vehicle, wheel, param, value);
}
- (double)__EXT_NATIVE__jolt_vehicle_drive:(double)vehicle arg1:(double)forward arg2:(double)right arg3:(double)brake arg4:(double)hand_brake
{
    return __EXT_NATIVE__jolt_vehicle_drive(vehicle, forward, right, brake, hand_brake);
}
- (double)__EXT_NATIVE__jolt_vehicle_write_wheels:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_vehicle_write_wheels(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_create
{
    return __EXT_NATIVE__jolt_ragdoll_def_create();
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_create_human:(double)height arg1:(double)mass
{
    return __EXT_NATIVE__jolt_ragdoll_def_create_human(height, mass);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_add:(double)def arg1:(double)parent arg2:(double)shape arg3:(double)x arg4:(double)y arg5:(double)z arg6:(double)rx arg7:(double)ry arg8:(double)rz
{
    return __EXT_NATIVE__jolt_ragdoll_def_add(def, parent, shape, x, y, z, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_set:(double)def arg1:(double)part arg2:(double)param arg3:(double)value
{
    return __EXT_NATIVE__jolt_ragdoll_def_set(def, part, param, value);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_count:(double)def
{
    return __EXT_NATIVE__jolt_ragdoll_def_count(def);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_get_shape:(double)def arg1:(double)part
{
    return __EXT_NATIVE__jolt_ragdoll_def_get_shape(def, part);
}
- (double)__EXT_NATIVE__jolt_ragdoll_def_destroy:(double)def
{
    return __EXT_NATIVE__jolt_ragdoll_def_destroy(def);
}
- (double)__EXT_NATIVE__jolt_ragdoll_create:(double)world arg1:(double)def arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)rx arg6:(double)ry arg7:(double)rz arg8:(double)layer arg9:(double)mask arg10:(double)first_slot
{
    return __EXT_NATIVE__jolt_ragdoll_create(world, def, x, y, z, rx, ry, rz, layer, mask, first_slot);
}
- (double)__EXT_NATIVE__jolt_ragdoll_destroy:(double)ragdoll
{
    return __EXT_NATIVE__jolt_ragdoll_destroy(ragdoll);
}
- (double)__EXT_NATIVE__jolt_ragdoll_count:(double)ragdoll
{
    return __EXT_NATIVE__jolt_ragdoll_count(ragdoll);
}
- (double)__EXT_NATIVE__jolt_ragdoll_get_body:(double)ragdoll arg1:(double)part
{
    return __EXT_NATIVE__jolt_ragdoll_get_body(ragdoll, part);
}
- (double)__EXT_NATIVE__jolt_ragdoll_get_constraint:(double)ragdoll arg1:(double)part
{
    return __EXT_NATIVE__jolt_ragdoll_get_constraint(ragdoll, part);
}
- (double)__EXT_NATIVE__jolt_ragdoll_set_pose:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_ragdoll_set_pose(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_ragdoll_follow_pose:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_ragdoll_follow_pose(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_ragdoll_read_pose:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_ragdoll_read_pose(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_ragdoll_set:(double)ragdoll arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_ragdoll_set(ragdoll, param, value);
}
- (double)__EXT_NATIVE__jolt_ragdoll_impulse:(double)ragdoll arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__jolt_ragdoll_impulse(ragdoll, x, y, z);
}
- (double)__EXT_NATIVE__jolt_soft_def_create_cloth:(double)columns arg1:(double)rows arg2:(double)cell
{
    return __EXT_NATIVE__jolt_soft_def_create_cloth(columns, rows, cell);
}
- (double)__EXT_NATIVE__jolt_soft_def_create_ball:(double)radius arg1:(double)detail
{
    return __EXT_NATIVE__jolt_soft_def_create_ball(radius, detail);
}
- (double)__EXT_NATIVE__jolt_soft_def_create_cube:(double)width arg1:(double)cells
{
    return __EXT_NATIVE__jolt_soft_def_create_cube(width, cells);
}
- (double)__EXT_NATIVE__jolt_soft_def_create_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_soft_def_create_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_soft_def_pin:(double)def arg1:(double)vertex arg2:(double)mass
{
    return __EXT_NATIVE__jolt_soft_def_pin(def, vertex, mass);
}
- (double)__EXT_NATIVE__jolt_soft_def_set:(double)def arg1:(double)param arg2:(double)value
{
    return __EXT_NATIVE__jolt_soft_def_set(def, param, value);
}
- (double)__EXT_NATIVE__jolt_soft_def_get:(double)def arg1:(double)param
{
    return __EXT_NATIVE__jolt_soft_def_get(def, param);
}
- (double)__EXT_NATIVE__jolt_soft_def_destroy:(double)def
{
    return __EXT_NATIVE__jolt_soft_def_destroy(def);
}
- (double)__EXT_NATIVE__jolt_soft_create:(double)world arg1:(double)def arg2:(double)mass arg3:(double)x arg4:(double)y arg5:(double)z arg6:(double)rx arg7:(double)ry arg8:(double)rz
{
    return __EXT_NATIVE__jolt_soft_create(world, def, mass, x, y, z, rx, ry, rz);
}
- (double)__EXT_NATIVE__jolt_soft_count_vertices:(double)body
{
    return __EXT_NATIVE__jolt_soft_count_vertices(body);
}
- (double)__EXT_NATIVE__jolt_soft_write_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_soft_write_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_soft_get_vertex:(double)body arg1:(double)vertex arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_soft_get_vertex(body, vertex, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_soft_move_vertex:(double)body arg1:(double)vertex arg2:(double)x arg3:(double)y arg4:(double)z
{
    return __EXT_NATIVE__jolt_soft_move_vertex(body, vertex, x, y, z);
}
- (double)__EXT_NATIVE__jolt_soft_wind:(double)body arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)seconds
{
    return __EXT_NATIVE__jolt_soft_wind(body, x, y, z, seconds);
}
- (double)__EXT_NATIVE__jolt_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_raycast_all:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_raycast_all(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_raycast_many:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_raycast_many(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shapecast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__jolt_shapecast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__jolt_shapecast_all:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_shapecast_all(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_overlap:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_overlap(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_overlap_sphere:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_overlap_sphere(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_overlap_box:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_overlap_box(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_overlap_point:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_overlap_point(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_debug_build:(double)world arg1:(double)flags arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)distance
{
    return __EXT_NATIVE__jolt_debug_build(world, flags, x, y, z, distance);
}
- (double)__EXT_NATIVE__jolt_debug_count_lines
{
    return __EXT_NATIVE__jolt_debug_count_lines();
}
- (double)__EXT_NATIVE__jolt_debug_read_triangles:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_debug_read_triangles(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__jolt_debug_read_lines:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__jolt_debug_read_lines(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMJolt_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMJolt_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMJolt_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMJolt_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

