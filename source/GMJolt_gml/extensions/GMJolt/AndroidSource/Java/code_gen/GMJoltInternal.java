package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMJoltBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMJoltInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMJolt_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMJolt_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMJolt_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMJolt_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__jolt_get_version()
    {
        return __EXT_JNI__jolt_get_version();
    }
    public double __EXT_NATIVE__jolt_last_error_code()
    {
        return __EXT_JNI__jolt_last_error_code();
    }
    public String __EXT_NATIVE__jolt_last_error()
    {
        return __EXT_JNI__jolt_last_error();
    }
    public double __EXT_NATIVE__jolt_is_valid(double handle)
    {
        return __EXT_JNI__jolt_is_valid(handle);
    }
    public double __EXT_NATIVE__jolt_handle_kind(double handle)
    {
        return __EXT_JNI__jolt_handle_kind(handle);
    }
    public double __EXT_NATIVE__jolt_destroy_all()
    {
        return __EXT_JNI__jolt_destroy_all();
    }
    public double __EXT_NATIVE__jolt_set_units(double units_per_metre)
    {
        return __EXT_JNI__jolt_set_units(units_per_metre);
    }
    public double __EXT_NATIVE__jolt_get_units()
    {
        return __EXT_JNI__jolt_get_units();
    }
    public double __EXT_NATIVE__jolt_set_threads(double threads)
    {
        return __EXT_JNI__jolt_set_threads(threads);
    }
    public double __EXT_NATIVE__jolt_get_threads()
    {
        return __EXT_JNI__jolt_get_threads();
    }
    public double __EXT_NATIVE__jolt_world_create(double gravity_x, double gravity_y, double gravity_z)
    {
        return __EXT_JNI__jolt_world_create(gravity_x, gravity_y, gravity_z);
    }
    public double __EXT_NATIVE__jolt_world_create_def(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_world_create_def(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_destroy(double world)
    {
        return __EXT_JNI__jolt_world_destroy(world);
    }
    public double __EXT_NATIVE__jolt_world_get(double world, double param)
    {
        return __EXT_JNI__jolt_world_get(world, param);
    }
    public double __EXT_NATIVE__jolt_world_set(double world, double param, double value)
    {
        return __EXT_JNI__jolt_world_set(world, param, value);
    }
    public double __EXT_NATIVE__jolt_world_update(double world, double seconds)
    {
        return __EXT_JNI__jolt_world_update(world, seconds);
    }
    public double __EXT_NATIVE__jolt_world_update_begin(double world, double seconds)
    {
        return __EXT_JNI__jolt_world_update_begin(world, seconds);
    }
    public double __EXT_NATIVE__jolt_world_update_step(double world)
    {
        return __EXT_JNI__jolt_world_update_step(world);
    }
    public double __EXT_NATIVE__jolt_world_step(double world, double seconds)
    {
        return __EXT_JNI__jolt_world_step(world, seconds);
    }
    public double __EXT_NATIVE__jolt_world_optimize(double world)
    {
        return __EXT_JNI__jolt_world_optimize(world);
    }
    public double __EXT_NATIVE__jolt_world_write_matrices(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_world_write_matrices(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_count_moved(double world)
    {
        return __EXT_JNI__jolt_world_count_moved(world);
    }
    public double __EXT_NATIVE__jolt_world_read_moved(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_world_read_moved(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_on_contact(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_world_on_contact(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_count_events(double world)
    {
        return __EXT_JNI__jolt_world_count_events(world);
    }
    public double __EXT_NATIVE__jolt_world_read_events(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_world_read_events(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_wake(double world, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__jolt_world_wake(world, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__jolt_world_explode(double world, double x, double y, double z, double radius, double speed, double lift, double mask)
    {
        return __EXT_JNI__jolt_world_explode(world, x, y, z, radius, speed, lift, mask);
    }
    public String __EXT_NATIVE__jolt_world_hash(double world)
    {
        return __EXT_JNI__jolt_world_hash(world);
    }
    public double __EXT_NATIVE__jolt_world_get_bounds(double world, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_world_get_bounds(world, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_world_save(double world)
    {
        return __EXT_JNI__jolt_world_save(world);
    }
    public double __EXT_NATIVE__jolt_world_restore(double world, double state)
    {
        return __EXT_JNI__jolt_world_restore(world, state);
    }
    public double __EXT_NATIVE__jolt_state_destroy(double state)
    {
        return __EXT_JNI__jolt_state_destroy(state);
    }
    public double __EXT_NATIVE__jolt_state_count_bytes(double state)
    {
        return __EXT_JNI__jolt_state_count_bytes(state);
    }
    public double __EXT_NATIVE__jolt_state_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_state_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_state_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_state_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_create_box(double width, double depth, double height, double corner)
    {
        return __EXT_JNI__jolt_shape_create_box(width, depth, height, corner);
    }
    public double __EXT_NATIVE__jolt_shape_create_sphere(double radius)
    {
        return __EXT_JNI__jolt_shape_create_sphere(radius);
    }
    public double __EXT_NATIVE__jolt_shape_create_capsule(double radius, double height, double axis)
    {
        return __EXT_JNI__jolt_shape_create_capsule(radius, height, axis);
    }
    public double __EXT_NATIVE__jolt_shape_create_tapered_capsule(double radius_bottom, double radius_top, double height, double axis)
    {
        return __EXT_JNI__jolt_shape_create_tapered_capsule(radius_bottom, radius_top, height, axis);
    }
    public double __EXT_NATIVE__jolt_shape_create_cylinder(double radius, double height, double axis)
    {
        return __EXT_JNI__jolt_shape_create_cylinder(radius, height, axis);
    }
    public double __EXT_NATIVE__jolt_shape_create_tapered_cylinder(double radius_bottom, double radius_top, double height, double axis)
    {
        return __EXT_JNI__jolt_shape_create_tapered_cylinder(radius_bottom, radius_top, height, axis);
    }
    public double __EXT_NATIVE__jolt_shape_create_plane(double nx, double ny, double nz, double distance, double size)
    {
        return __EXT_JNI__jolt_shape_create_plane(nx, ny, nz, distance, size);
    }
    public double __EXT_NATIVE__jolt_shape_create_hull(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_create_hull(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_create_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_create_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_create_heightfield(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_create_heightfield(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_create_blocks(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_create_blocks(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_heightfield_set(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_heightfield_set(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_heightfield_get(double shape, double x, double y)
    {
        return __EXT_JNI__jolt_shape_heightfield_get(shape, x, y);
    }
    public double __EXT_NATIVE__jolt_shape_create_compound()
    {
        return __EXT_JNI__jolt_shape_create_compound();
    }
    public double __EXT_NATIVE__jolt_shape_compound_add(double compound, double shape, double x, double y, double z, double rx, double ry, double rz, double user)
    {
        return __EXT_JNI__jolt_shape_compound_add(compound, shape, x, y, z, rx, ry, rz, user);
    }
    public double __EXT_NATIVE__jolt_shape_create_moved(double shape, double x, double y, double z, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_shape_create_moved(shape, x, y, z, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_shape_create_scaled(double shape, double sx, double sy, double sz)
    {
        return __EXT_JNI__jolt_shape_create_scaled(shape, sx, sy, sz);
    }
    public double __EXT_NATIVE__jolt_shape_create_centered(double shape, double x, double y, double z)
    {
        return __EXT_JNI__jolt_shape_create_centered(shape, x, y, z);
    }
    public double __EXT_NATIVE__jolt_shape_destroy(double shape)
    {
        return __EXT_JNI__jolt_shape_destroy(shape);
    }
    public double __EXT_NATIVE__jolt_shape_get(double shape, double param)
    {
        return __EXT_JNI__jolt_shape_get(shape, param);
    }
    public double __EXT_NATIVE__jolt_shape_set(double shape, double param, double value)
    {
        return __EXT_JNI__jolt_shape_set(shape, param, value);
    }
    public double __EXT_NATIVE__jolt_shape_get_bounds(double shape, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_shape_get_bounds(shape, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_count_bytes(double shape)
    {
        return __EXT_JNI__jolt_shape_count_bytes(shape);
    }
    public double __EXT_NATIVE__jolt_shape_write(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_write(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shape_count_vertices(double shape)
    {
        return __EXT_JNI__jolt_shape_count_vertices(shape);
    }
    public double __EXT_NATIVE__jolt_shape_write_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shape_write_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_create(double world, double shape, double type, double x, double y, double z, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_body_create(world, shape, type, x, y, z, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_body_create_def(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_body_create_def(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_create_many(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_body_create_many(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_destroy(double body)
    {
        return __EXT_JNI__jolt_body_destroy(body);
    }
    public double __EXT_NATIVE__jolt_body_get(double body, double param)
    {
        return __EXT_JNI__jolt_body_get(body, param);
    }
    public double __EXT_NATIVE__jolt_body_set(double body, double param, double value)
    {
        return __EXT_JNI__jolt_body_set(body, param, value);
    }
    public double __EXT_NATIVE__jolt_body_get_transform(double body, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_transform(body, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_get_center(double body, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_center(body, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_get_bounds(double body, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_bounds(body, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_set_position(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_set_position(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_set_rotation(double body, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_body_set_rotation(body, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_body_set_quaternion(double body, double qx, double qy, double qz, double qw)
    {
        return __EXT_JNI__jolt_body_set_quaternion(body, qx, qy, qz, qw);
    }
    public double __EXT_NATIVE__jolt_body_move_to(double body, double x, double y, double z, double rx, double ry, double rz, double seconds)
    {
        return __EXT_JNI__jolt_body_move_to(body, x, y, z, rx, ry, rz, seconds);
    }
    public double __EXT_NATIVE__jolt_body_set_velocity(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_set_velocity(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_add_velocity(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_add_velocity(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_set_turn(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_set_turn(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_get_velocity(double body, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_velocity(body, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_get_turn(double body, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_turn(body, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_get_point_velocity(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_get_point_velocity(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_impulse(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_impulse(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_impulse_at(double body, double x, double y, double z, double px, double py, double pz)
    {
        return __EXT_JNI__jolt_body_impulse_at(body, x, y, z, px, py, pz);
    }
    public double __EXT_NATIVE__jolt_body_turn_impulse(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_turn_impulse(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_force(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_force(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_force_at(double body, double x, double y, double z, double px, double py, double pz)
    {
        return __EXT_JNI__jolt_body_force_at(body, x, y, z, px, py, pz);
    }
    public double __EXT_NATIVE__jolt_body_torque(double body, double x, double y, double z)
    {
        return __EXT_JNI__jolt_body_torque(body, x, y, z);
    }
    public double __EXT_NATIVE__jolt_body_float(double body, double x, double y, double z, double nx, double ny, double nz, double buoyancy, double drag, double turn_drag, double flow_x, double flow_y, double flow_z, double seconds)
    {
        return __EXT_JNI__jolt_body_float(body, x, y, z, nx, ny, nz, buoyancy, drag, turn_drag, flow_x, flow_y, flow_z, seconds);
    }
    public double __EXT_NATIVE__jolt_body_to_world(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_to_world(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_to_local(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_body_to_local(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_is_touching(double body, double body_b)
    {
        return __EXT_JNI__jolt_body_is_touching(body, body_b);
    }
    public double __EXT_NATIVE__jolt_body_read_touching(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_body_read_touching(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_body_set_collision(double body, double body_b, double collide)
    {
        return __EXT_JNI__jolt_body_set_collision(body, body_b, collide);
    }
    public double __EXT_NATIVE__jolt_constraint_create_fixed(double a, double b)
    {
        return __EXT_JNI__jolt_constraint_create_fixed(a, b);
    }
    public double __EXT_NATIVE__jolt_constraint_create_point(double a, double b, double x, double y, double z)
    {
        return __EXT_JNI__jolt_constraint_create_point(a, b, x, y, z);
    }
    public double __EXT_NATIVE__jolt_constraint_create_distance(double a, double b, double x1, double y1, double z1, double x2, double y2, double z2, double minimum, double maximum)
    {
        return __EXT_JNI__jolt_constraint_create_distance(a, b, x1, y1, z1, x2, y2, z2, minimum, maximum);
    }
    public double __EXT_NATIVE__jolt_constraint_create_hinge(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
    {
        return __EXT_JNI__jolt_constraint_create_hinge(a, b, x, y, z, ax, ay, az, minimum, maximum);
    }
    public double __EXT_NATIVE__jolt_constraint_create_slider(double a, double b, double x, double y, double z, double ax, double ay, double az, double minimum, double maximum)
    {
        return __EXT_JNI__jolt_constraint_create_slider(a, b, x, y, z, ax, ay, az, minimum, maximum);
    }
    public double __EXT_NATIVE__jolt_constraint_create_cone(double a, double b, double x, double y, double z, double ax, double ay, double az, double angle)
    {
        return __EXT_JNI__jolt_constraint_create_cone(a, b, x, y, z, ax, ay, az, angle);
    }
    public double __EXT_NATIVE__jolt_constraint_create_swing_twist(double a, double b, double x, double y, double z, double ax, double ay, double az, double swing_y, double swing_z, double twist_min, double twist_max)
    {
        return __EXT_JNI__jolt_constraint_create_swing_twist(a, b, x, y, z, ax, ay, az, swing_y, swing_z, twist_min, twist_max);
    }
    public double __EXT_NATIVE__jolt_constraint_create_six_dof(double a, double b, double x, double y, double z, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_constraint_create_six_dof(a, b, x, y, z, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_constraint_create_pulley(double a, double b, double x1, double y1, double z1, double fixed_x1, double fixed_y1, double fixed_z1, double x2, double y2, double z2, double fixed_x2, double fixed_y2, double fixed_z2, double ratio)
    {
        return __EXT_JNI__jolt_constraint_create_pulley(a, b, x1, y1, z1, fixed_x1, fixed_y1, fixed_z1, x2, y2, z2, fixed_x2, fixed_y2, fixed_z2, ratio);
    }
    public double __EXT_NATIVE__jolt_constraint_create_gear(double hinge_a, double hinge_b, double ratio)
    {
        return __EXT_JNI__jolt_constraint_create_gear(hinge_a, hinge_b, ratio);
    }
    public double __EXT_NATIVE__jolt_constraint_create_rack(double hinge, double slider, double ratio)
    {
        return __EXT_JNI__jolt_constraint_create_rack(hinge, slider, ratio);
    }
    public double __EXT_NATIVE__jolt_constraint_create_path(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_constraint_create_path(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_constraint_destroy(double constraint)
    {
        return __EXT_JNI__jolt_constraint_destroy(constraint);
    }
    public double __EXT_NATIVE__jolt_constraint_get(double constraint, double param)
    {
        return __EXT_JNI__jolt_constraint_get(constraint, param);
    }
    public double __EXT_NATIVE__jolt_constraint_set(double constraint, double param, double value)
    {
        return __EXT_JNI__jolt_constraint_set(constraint, param, value);
    }
    public double __EXT_NATIVE__jolt_constraint_get_axis(double constraint, double axis, double param)
    {
        return __EXT_JNI__jolt_constraint_get_axis(constraint, axis, param);
    }
    public double __EXT_NATIVE__jolt_constraint_set_axis(double constraint, double axis, double param, double value)
    {
        return __EXT_JNI__jolt_constraint_set_axis(constraint, axis, param, value);
    }
    public double __EXT_NATIVE__jolt_constraint_set_target(double constraint, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_constraint_set_target(constraint, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_constraint_get_position(double constraint, double which, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_constraint_get_position(constraint, which, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_character_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_character_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_character_destroy(double character)
    {
        return __EXT_JNI__jolt_character_destroy(character);
    }
    public double __EXT_NATIVE__jolt_character_move(double character, double x, double y, double z)
    {
        return __EXT_JNI__jolt_character_move(character, x, y, z);
    }
    public double __EXT_NATIVE__jolt_character_jump(double character)
    {
        return __EXT_JNI__jolt_character_jump(character);
    }
    public double __EXT_NATIVE__jolt_character_cut_jump(double character, double factor)
    {
        return __EXT_JNI__jolt_character_cut_jump(character, factor);
    }
    public double __EXT_NATIVE__jolt_character_push(double character, double x, double y, double z)
    {
        return __EXT_JNI__jolt_character_push(character, x, y, z);
    }
    public double __EXT_NATIVE__jolt_character_teleport(double character, double x, double y, double z)
    {
        return __EXT_JNI__jolt_character_teleport(character, x, y, z);
    }
    public double __EXT_NATIVE__jolt_character_get(double character, double param)
    {
        return __EXT_JNI__jolt_character_get(character, param);
    }
    public double __EXT_NATIVE__jolt_character_set(double character, double param, double value)
    {
        return __EXT_JNI__jolt_character_set(character, param, value);
    }
    public double __EXT_NATIVE__jolt_character_get_position(double character, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_character_get_position(character, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_character_read_contacts(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_character_read_contacts(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_vehicle_create(double body, double type)
    {
        return __EXT_JNI__jolt_vehicle_create(body, type);
    }
    public double __EXT_NATIVE__jolt_vehicle_destroy(double vehicle)
    {
        return __EXT_JNI__jolt_vehicle_destroy(vehicle);
    }
    public double __EXT_NATIVE__jolt_vehicle_add_wheel(double vehicle, double x, double y, double z, double radius, double width)
    {
        return __EXT_JNI__jolt_vehicle_add_wheel(vehicle, x, y, z, radius, width);
    }
    public double __EXT_NATIVE__jolt_vehicle_get(double vehicle, double param)
    {
        return __EXT_JNI__jolt_vehicle_get(vehicle, param);
    }
    public double __EXT_NATIVE__jolt_vehicle_set(double vehicle, double param, double value)
    {
        return __EXT_JNI__jolt_vehicle_set(vehicle, param, value);
    }
    public double __EXT_NATIVE__jolt_vehicle_wheel_get(double vehicle, double wheel, double param)
    {
        return __EXT_JNI__jolt_vehicle_wheel_get(vehicle, wheel, param);
    }
    public double __EXT_NATIVE__jolt_vehicle_wheel_set(double vehicle, double wheel, double param, double value)
    {
        return __EXT_JNI__jolt_vehicle_wheel_set(vehicle, wheel, param, value);
    }
    public double __EXT_NATIVE__jolt_vehicle_drive(double vehicle, double forward, double right, double brake, double hand_brake)
    {
        return __EXT_JNI__jolt_vehicle_drive(vehicle, forward, right, brake, hand_brake);
    }
    public double __EXT_NATIVE__jolt_vehicle_write_wheels(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_vehicle_write_wheels(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_create()
    {
        return __EXT_JNI__jolt_ragdoll_def_create();
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_create_human(double height, double mass)
    {
        return __EXT_JNI__jolt_ragdoll_def_create_human(height, mass);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_add(double def, double parent, double shape, double x, double y, double z, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_ragdoll_def_add(def, parent, shape, x, y, z, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_set(double def, double part, double param, double value)
    {
        return __EXT_JNI__jolt_ragdoll_def_set(def, part, param, value);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_count(double def)
    {
        return __EXT_JNI__jolt_ragdoll_def_count(def);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_get_shape(double def, double part)
    {
        return __EXT_JNI__jolt_ragdoll_def_get_shape(def, part);
    }
    public double __EXT_NATIVE__jolt_ragdoll_def_destroy(double def)
    {
        return __EXT_JNI__jolt_ragdoll_def_destroy(def);
    }
    public double __EXT_NATIVE__jolt_ragdoll_create(double world, double def, double x, double y, double z, double rx, double ry, double rz, double layer, double mask, double first_slot)
    {
        return __EXT_JNI__jolt_ragdoll_create(world, def, x, y, z, rx, ry, rz, layer, mask, first_slot);
    }
    public double __EXT_NATIVE__jolt_ragdoll_destroy(double ragdoll)
    {
        return __EXT_JNI__jolt_ragdoll_destroy(ragdoll);
    }
    public double __EXT_NATIVE__jolt_ragdoll_count(double ragdoll)
    {
        return __EXT_JNI__jolt_ragdoll_count(ragdoll);
    }
    public double __EXT_NATIVE__jolt_ragdoll_get_body(double ragdoll, double part)
    {
        return __EXT_JNI__jolt_ragdoll_get_body(ragdoll, part);
    }
    public double __EXT_NATIVE__jolt_ragdoll_get_constraint(double ragdoll, double part)
    {
        return __EXT_JNI__jolt_ragdoll_get_constraint(ragdoll, part);
    }
    public double __EXT_NATIVE__jolt_ragdoll_set_pose(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_ragdoll_set_pose(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_ragdoll_follow_pose(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_ragdoll_follow_pose(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_ragdoll_read_pose(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_ragdoll_read_pose(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_ragdoll_set(double ragdoll, double param, double value)
    {
        return __EXT_JNI__jolt_ragdoll_set(ragdoll, param, value);
    }
    public double __EXT_NATIVE__jolt_ragdoll_impulse(double ragdoll, double x, double y, double z)
    {
        return __EXT_JNI__jolt_ragdoll_impulse(ragdoll, x, y, z);
    }
    public double __EXT_NATIVE__jolt_soft_def_create_cloth(double columns, double rows, double cell)
    {
        return __EXT_JNI__jolt_soft_def_create_cloth(columns, rows, cell);
    }
    public double __EXT_NATIVE__jolt_soft_def_create_ball(double radius, double detail)
    {
        return __EXT_JNI__jolt_soft_def_create_ball(radius, detail);
    }
    public double __EXT_NATIVE__jolt_soft_def_create_cube(double width, double cells)
    {
        return __EXT_JNI__jolt_soft_def_create_cube(width, cells);
    }
    public double __EXT_NATIVE__jolt_soft_def_create_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_soft_def_create_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_soft_def_pin(double def, double vertex, double mass)
    {
        return __EXT_JNI__jolt_soft_def_pin(def, vertex, mass);
    }
    public double __EXT_NATIVE__jolt_soft_def_set(double def, double param, double value)
    {
        return __EXT_JNI__jolt_soft_def_set(def, param, value);
    }
    public double __EXT_NATIVE__jolt_soft_def_get(double def, double param)
    {
        return __EXT_JNI__jolt_soft_def_get(def, param);
    }
    public double __EXT_NATIVE__jolt_soft_def_destroy(double def)
    {
        return __EXT_JNI__jolt_soft_def_destroy(def);
    }
    public double __EXT_NATIVE__jolt_soft_create(double world, double def, double mass, double x, double y, double z, double rx, double ry, double rz)
    {
        return __EXT_JNI__jolt_soft_create(world, def, mass, x, y, z, rx, ry, rz);
    }
    public double __EXT_NATIVE__jolt_soft_count_vertices(double body)
    {
        return __EXT_JNI__jolt_soft_count_vertices(body);
    }
    public double __EXT_NATIVE__jolt_soft_write_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_soft_write_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_soft_get_vertex(double body, double vertex, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_soft_get_vertex(body, vertex, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_soft_move_vertex(double body, double vertex, double x, double y, double z)
    {
        return __EXT_JNI__jolt_soft_move_vertex(body, vertex, x, y, z);
    }
    public double __EXT_NATIVE__jolt_soft_wind(double body, double x, double y, double z, double seconds)
    {
        return __EXT_JNI__jolt_soft_wind(body, x, y, z, seconds);
    }
    public double __EXT_NATIVE__jolt_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_raycast_all(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_raycast_all(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_raycast_many(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_raycast_many(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shapecast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__jolt_shapecast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__jolt_shapecast_all(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_shapecast_all(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_overlap(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_overlap(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_overlap_sphere(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_overlap_sphere(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_overlap_box(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_overlap_box(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_overlap_point(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_overlap_point(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_debug_build(double world, double flags, double x, double y, double z, double distance)
    {
        return __EXT_JNI__jolt_debug_build(world, flags, x, y, z, distance);
    }
    public double __EXT_NATIVE__jolt_debug_count_lines()
    {
        return __EXT_JNI__jolt_debug_count_lines();
    }
    public double __EXT_NATIVE__jolt_debug_read_triangles(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_debug_read_triangles(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__jolt_debug_read_lines(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__jolt_debug_read_lines(__arg_buffer, __arg_buffer_length);
    }
}