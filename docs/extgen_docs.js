/**
 * @function_partial jolt_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial jolt_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial jolt_is_valid
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial jolt_handle_kind
 * @param {Real} handle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_destroy_all
 * @function_end
 */

/**
 * @function_partial jolt_set_units
 * @param {Real} units_per_metre
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_get_units
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_set_threads
 * @param {Real} threads
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_get_threads
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_create
 * @param {Real} gravity_x
 * @param {Real} gravity_y
 * @param {Real} gravity_z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_create_def
 * @param {Struct.JoltWorldDef} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_destroy
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_get
 * @param {Real} world
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_set
 * @param {Real} world
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_update
 * @param {Real} world
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_update_begin
 * @param {Real} world
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_update_step
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_step
 * @param {Real} world
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_optimize
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_write_matrices
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} stride
 * @param {Bool} all
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_count_moved
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_read_moved
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_on_contact
 * @param {Real} world
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_count_events
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_read_events
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_wake
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_explode
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} speed
 * @param {Real} lift
 * @param {Real} mask
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_hash
 * @param {Real} world
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial jolt_world_get_bounds
 * @param {Real} world
 * @returns {Struct.JoltBounds}
 * @function_end
 */

/**
 * @function_partial jolt_world_save
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_world_restore
 * @param {Real} world
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_state_destroy
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_state_count_bytes
 * @param {Real} state
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_state_write
 * @param {Real} state
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_state_read
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_box
 * @param {Real} width
 * @param {Real} depth
 * @param {Real} height
 * @param {Real} corner
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_sphere
 * @param {Real} radius
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_capsule
 * @param {Real} radius
 * @param {Real} height
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_tapered_capsule
 * @param {Real} radius_bottom
 * @param {Real} radius_top
 * @param {Real} height
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_cylinder
 * @param {Real} radius
 * @param {Real} height
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_tapered_cylinder
 * @param {Real} radius_bottom
 * @param {Real} radius_top
 * @param {Real} height
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_plane
 * @param {Real} nx
 * @param {Real} ny
 * @param {Real} nz
 * @param {Real} distance
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_hull
 * @param {Buffer} vertices
 * @param {Real} offset
 * @param {Real} stride
 * @param {Real} count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_mesh
 * @param {Buffer} vertices
 * @param {Real} offset
 * @param {Real} stride
 * @param {Real} vertex_count
 * @param {Buffer} indices
 * @param {Real} index_offset
 * @param {Real} index_count
 * @param {Real} index_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_heightfield
 * @param {Buffer} heights
 * @param {Real} offset
 * @param {Real} type
 * @param {Real} columns
 * @param {Real} rows
 * @param {Real} cell
 * @param {Real} z_scale
 * @param {Real} hole
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_blocks
 * @param {Buffer} blocks
 * @param {Real} offset
 * @param {Real} type
 * @param {Real} width
 * @param {Real} length
 * @param {Real} height
 * @param {Real} border
 * @param {Real} cell
 * @param {Buffer} solid
 * @param {Real} solid_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_heightfield_set
 * @param {Real} shape
 * @param {Real} column
 * @param {Real} row
 * @param {Real} columns
 * @param {Real} rows
 * @param {Buffer} heights
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_heightfield_get
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_compound
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_compound_add
 * @param {Real} compound
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} user
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_moved
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_scaled
 * @param {Real} shape
 * @param {Real} sx
 * @param {Real} sy
 * @param {Real} sz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_create_centered
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_destroy
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_get
 * @param {Real} shape
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_set
 * @param {Real} shape
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_get_bounds
 * @param {Real} shape
 * @returns {Struct.JoltBounds}
 * @function_end
 */

/**
 * @function_partial jolt_shape_count_bytes
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_write
 * @param {Real} shape
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_read
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_count_vertices
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shape_write_mesh
 * @param {Real} shape
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_create
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} type
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_create_def
 * @param {Real} world
 * @param {Struct.JoltBodyDef} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_create_many
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} type
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} count
 * @param {Real} first_slot
 * @param {Buffer} handles
 * @param {Real} handles_offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_destroy
 * @param {Real} body
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_get
 * @param {Real} body
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set
 * @param {Real} body
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_transform
 * @param {Real} body
 * @returns {Struct.JoltTransform}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_center
 * @param {Real} body
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_bounds
 * @param {Real} body
 * @returns {Struct.JoltBounds}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_position
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_rotation
 * @param {Real} body
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_quaternion
 * @param {Real} body
 * @param {Real} qx
 * @param {Real} qy
 * @param {Real} qz
 * @param {Real} qw
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_move_to
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_velocity
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_add_velocity
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_turn
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_velocity
 * @param {Real} body
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_turn
 * @param {Real} body
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_get_point_velocity
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_impulse
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_impulse_at
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} px
 * @param {Real} py
 * @param {Real} pz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_turn_impulse
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_force
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_force_at
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} px
 * @param {Real} py
 * @param {Real} pz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_torque
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_float
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} nx
 * @param {Real} ny
 * @param {Real} nz
 * @param {Real} buoyancy
 * @param {Real} drag
 * @param {Real} turn_drag
 * @param {Real} flow_x
 * @param {Real} flow_y
 * @param {Real} flow_z
 * @param {Real} seconds
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial jolt_body_to_world
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_to_local
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_body_is_touching
 * @param {Real} body
 * @param {Real} body_b
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial jolt_body_read_touching
 * @param {Real} body
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_body_set_collision
 * @param {Real} body
 * @param {Real} body_b
 * @param {Bool} collide
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_fixed
 * @param {Real} a
 * @param {Real} b
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_point
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_distance
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} minimum
 * @param {Real} maximum
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_hinge
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} ax
 * @param {Real} ay
 * @param {Real} az
 * @param {Real} minimum
 * @param {Real} maximum
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_slider
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} ax
 * @param {Real} ay
 * @param {Real} az
 * @param {Real} minimum
 * @param {Real} maximum
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_cone
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} ax
 * @param {Real} ay
 * @param {Real} az
 * @param {Real} angle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_swing_twist
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} ax
 * @param {Real} ay
 * @param {Real} az
 * @param {Real} swing_y
 * @param {Real} swing_z
 * @param {Real} twist_min
 * @param {Real} twist_max
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_six_dof
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_pulley
 * @param {Real} a
 * @param {Real} b
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} fixed_x1
 * @param {Real} fixed_y1
 * @param {Real} fixed_z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} fixed_x2
 * @param {Real} fixed_y2
 * @param {Real} fixed_z2
 * @param {Real} ratio
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_gear
 * @param {Real} hinge_a
 * @param {Real} hinge_b
 * @param {Real} ratio
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_rack
 * @param {Real} hinge
 * @param {Real} slider
 * @param {Real} ratio
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_create_path
 * @param {Real} a
 * @param {Real} b
 * @param {Buffer} points
 * @param {Real} offset
 * @param {Real} count
 * @param {Bool} loop
 * @param {Real} turn
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_destroy
 * @param {Real} constraint
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_get
 * @param {Real} constraint
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_set
 * @param {Real} constraint
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_get_axis
 * @param {Real} constraint
 * @param {Real} axis
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_set_axis
 * @param {Real} constraint
 * @param {Real} axis
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_set_target
 * @param {Real} constraint
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_constraint_get_position
 * @param {Real} constraint
 * @param {Real} which
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_character_create
 * @param {Real} world
 * @param {Struct.JoltCharacterDef} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_destroy
 * @param {Real} character
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_move
 * @param {Real} character
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_jump
 * @param {Real} character
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial jolt_character_cut_jump
 * @param {Real} character
 * @param {Real} factor
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_push
 * @param {Real} character
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_teleport
 * @param {Real} character
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_get
 * @param {Real} character
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_set
 * @param {Real} character
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_character_get_position
 * @param {Real} character
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_character_read_contacts
 * @param {Real} character
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_create
 * @param {Real} body
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_destroy
 * @param {Real} vehicle
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_add_wheel
 * @param {Real} vehicle
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} width
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_get
 * @param {Real} vehicle
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_set
 * @param {Real} vehicle
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_wheel_get
 * @param {Real} vehicle
 * @param {Real} wheel
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_wheel_set
 * @param {Real} vehicle
 * @param {Real} wheel
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_drive
 * @param {Real} vehicle
 * @param {Real} forward
 * @param {Real} right
 * @param {Real} brake
 * @param {Real} hand_brake
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_vehicle_write_wheels
 * @param {Real} vehicle
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_create_human
 * @param {Real} height
 * @param {Real} mass
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_add
 * @param {Real} def
 * @param {Real} parent
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_set
 * @param {Real} def
 * @param {Real} part
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_count
 * @param {Real} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_get_shape
 * @param {Real} def
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_def_destroy
 * @param {Real} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_create
 * @param {Real} world
 * @param {Real} def
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} layer
 * @param {Real} mask
 * @param {Real} first_slot
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_destroy
 * @param {Real} ragdoll
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_count
 * @param {Real} ragdoll
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_get_body
 * @param {Real} ragdoll
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_get_constraint
 * @param {Real} ragdoll
 * @param {Real} part
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_set_pose
 * @param {Real} ragdoll
 * @param {Buffer} matrices
 * @param {Real} offset
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_follow_pose
 * @param {Real} ragdoll
 * @param {Buffer} matrices
 * @param {Real} offset
 * @param {Real} strength
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_read_pose
 * @param {Real} ragdoll
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_set
 * @param {Real} ragdoll
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_ragdoll_impulse
 * @param {Real} ragdoll
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_create_cloth
 * @param {Real} columns
 * @param {Real} rows
 * @param {Real} cell
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_create_ball
 * @param {Real} radius
 * @param {Real} detail
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_create_cube
 * @param {Real} width
 * @param {Real} cells
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_create_mesh
 * @param {Buffer} vertices
 * @param {Real} offset
 * @param {Real} stride
 * @param {Real} vertex_count
 * @param {Buffer} indices
 * @param {Real} index_offset
 * @param {Real} index_count
 * @param {Real} index_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_pin
 * @param {Real} def
 * @param {Real} vertex
 * @param {Real} mass
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_set
 * @param {Real} def
 * @param {Real} param
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_get
 * @param {Real} def
 * @param {Real} param
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_def_destroy
 * @param {Real} def
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_create
 * @param {Real} world
 * @param {Real} def
 * @param {Real} mass
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_count_vertices
 * @param {Real} body
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_write_mesh
 * @param {Real} body
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_get_vertex
 * @param {Real} body
 * @param {Real} vertex
 * @returns {Struct.JoltVec3}
 * @function_end
 */

/**
 * @function_partial jolt_soft_move_vertex
 * @param {Real} body
 * @param {Real} vertex
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_soft_wind
 * @param {Real} body
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} seconds
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_raycast
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @returns {Struct.JoltHit}
 * @function_end
 */

/**
 * @function_partial jolt_raycast_all
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_raycast_many
 * @param {Real} world
 * @param {Buffer} rays
 * @param {Real} rays_offset
 * @param {Real} count
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_shapecast
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @returns {Struct.JoltHit}
 * @function_end
 */

/**
 * @function_partial jolt_shapecast_all
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_overlap
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} rx
 * @param {Real} ry
 * @param {Real} rz
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_overlap_sphere
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_overlap_box
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_overlap_point
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} mask
 * @param {Real} ignore
 * @param {Real} flags
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_debug_build
 * @param {Real} world
 * @param {Real} flags
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} distance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_debug_count_lines
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_debug_read_triangles
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial jolt_debug_read_lines
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial JoltWorldDef
 * @member {Real} [gravity_x]
 * @member {Real} [gravity_y]
 * @member {Real} [gravity_z]
 * @member {Real} [max_bodies]
 * @member {Real} [step_rate]
 * @member {Real} [max_contacts]
 * @struct_end
 */

/**
 * @struct_partial JoltBodyDef
 * @member {Real} [shape]
 * @member {Real} [type]
 * @member {Real} [x]
 * @member {Real} [y]
 * @member {Real} [z]
 * @member {Real} [rx]
 * @member {Real} [ry]
 * @member {Real} [rz]
 * @member {Real} [qx]
 * @member {Real} [qy]
 * @member {Real} [qz]
 * @member {Real} [qw]
 * @member {Real} [velocity_x]
 * @member {Real} [velocity_y]
 * @member {Real} [velocity_z]
 * @member {Real} [turn_x]
 * @member {Real} [turn_y]
 * @member {Real} [turn_z]
 * @member {Real} [user]
 * @member {Real} [slot]
 * @member {Real} [layer]
 * @member {Real} [mask]
 * @member {Real} [group]
 * @member {Bool} [sensor]
 * @member {Real} [events]
 * @member {Real} [friction]
 * @member {Real} [bounce]
 * @member {Real} [mass]
 * @member {Real} [gravity_scale]
 * @member {Real} [linear_damping]
 * @member {Real} [angular_damping]
 * @member {Bool} [bullet]
 * @member {Bool} [allow_sleep]
 * @member {Bool} [asleep]
 * @member {Bool} [internal_edges]
 * @struct_end
 */

/**
 * @struct_partial JoltCharacterDef
 * @member {Real} [x]
 * @member {Real} [y]
 * @member {Real} [z]
 * @member {Real} [height]
 * @member {Real} [radius]
 * @member {Real} [user]
 * @member {Real} [slot]
 * @member {Real} [layer]
 * @member {Real} [mask]
 * @member {Real} [group]
 * @member {Real} [max_slope]
 * @member {Real} [step_height]
 * @member {Real} [mass]
 * @member {Real} [strength]
 * @member {Real} [jump_speed]
 * @member {Real} [acceleration]
 * @member {Real} [air_acceleration]
 * @member {Real} [gravity_scale]
 * @member {Real} [jumps]
 * @struct_end
 */

/**
 * @struct_partial JoltVec3
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @struct_end
 */

/**
 * @struct_partial JoltTransform
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} rx
 * @member {Real} ry
 * @member {Real} rz
 * @member {Real} qx
 * @member {Real} qy
 * @member {Real} qz
 * @member {Real} qw
 * @struct_end
 */

/**
 * @struct_partial JoltBounds
 * @member {Real} x1
 * @member {Real} y1
 * @member {Real} z1
 * @member {Real} x2
 * @member {Real} y2
 * @member {Real} z2
 * @struct_end
 */

/**
 * @struct_partial JoltHit
 * @member {Real} body
 * @member {Real} user
 * @member {Real} fraction
 * @member {Real} distance
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} nx
 * @member {Real} ny
 * @member {Real} nz
 * @member {Real} part
 * @member {Real} triangle
 * @struct_end
 */

/**
 * @enum_partial JoltError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member BufferTooSmall
 * @member InvalidData
 * @member WrongKind
 * @member NotSupported
 * @member Busy
 * @member LimitReached
 * @member NoRoom
 * @enum_end
 */

/**
 * @enum_partial JoltKind
 * @member None
 * @member World
 * @member Shape
 * @member Body
 * @member Constraint
 * @member Character
 * @member Vehicle
 * @member Ragdoll
 * @member RagdollDef
 * @member SoftDef
 * @member State
 * @enum_end
 */

/**
 * @enum_partial JoltBody
 * @member Static
 * @member Kinematic
 * @member Dynamic
 * @member Soft
 * @enum_end
 */

/**
 * @enum_partial JoltShape
 * @member Sphere
 * @member Box
 * @member Capsule
 * @member TaperedCapsule
 * @member Cylinder
 * @member TaperedCylinder
 * @member Plane
 * @member Hull
 * @member Mesh
 * @member HeightField
 * @member Compound
 * @member Moved
 * @member Scaled
 * @member Centered
 * @member Empty
 * @enum_end
 */

/**
 * @enum_partial JoltConstraint
 * @member Fixed
 * @member Point
 * @member Distance
 * @member Hinge
 * @member Slider
 * @member Cone
 * @member SwingTwist
 * @member SixDof
 * @member Pulley
 * @member Gear
 * @member Rack
 * @member Path
 * @enum_end
 */

/**
 * @enum_partial JoltAxis
 * @member MoveX
 * @member MoveY
 * @member MoveZ
 * @member TurnX
 * @member TurnY
 * @member TurnZ
 * @enum_end
 */

/**
 * @enum_partial JoltMotor
 * @member Off
 * @member Speed
 * @member Position
 * @member Both
 * @enum_end
 */

/**
 * @enum_partial JoltEvent
 * @member Begin
 * @member Stay
 * @member End
 * @member Break
 * @enum_end
 */

/**
 * @enum_partial JoltEvents
 * @member None
 * @member Touch
 * @member Stay
 * @enum_end
 */

/**
 * @enum_partial JoltGround
 * @member Standing
 * @member Sliding
 * @member Touching
 * @member Air
 * @enum_end
 */

/**
 * @enum_partial JoltVehicle
 * @member Wheels
 * @member Tracks
 * @member Motorcycle
 * @enum_end
 */

/**
 * @enum_partial JoltDebug
 * @member Shapes
 * @member Wires
 * @member Bounds
 * @member Constraints
 * @member Contacts
 * @member Axes
 * @member Velocities
 * @member Characters
 * @member Vehicles
 * @member Static
 * @member Sensors
 * @member Standard
 * @enum_end
 */

/**
 * @enum_partial JoltIndex
 * @member None
 * @member U16
 * @member U32
 * @enum_end
 */

/**
 * @enum_partial JoltHeights
 * @member F32
 * @member U16
 * @member U8
 * @member S16
 * @enum_end
 */

/**
 * @enum_partial JoltPathTurn
 * @member Free
 * @member AroundPath
 * @member AroundUp
 * @member AroundSide
 * @member Keep
 * @member Fixed
 * @enum_end
 */

/**
 * @enum_partial JoltSolid
 * @member Default
 * @member Sensors
 * @member BackFaces
 * @member NoStatic
 * @member NoMoving
 * @member Precise
 * @enum_end
 */

/**
 * @enum_partial JoltHuman
 * @member Hips
 * @member Belly
 * @member Chest
 * @member Head
 * @member UpperArmL
 * @member LowerArmL
 * @member HandL
 * @member UpperArmR
 * @member LowerArmR
 * @member HandR
 * @member UpperLegL
 * @member LowerLegL
 * @member FootL
 * @member UpperLegR
 * @member LowerLegR
 * @member FootR
 * @member Count
 * @enum_end
 */

/**
 * @enum_partial JoltWorldParam
 * @member GravityX
 * @member GravityY
 * @member GravityZ
 * @member StepRate
 * @member MaxSteps
 * @member SubSteps
 * @member Alpha
 * @member Steps
 * @member Time
 * @member VelocityIterations
 * @member PositionIterations
 * @member Sleeping
 * @member SleepTime
 * @member SleepSpeed
 * @member BounceSpeed
 * @member Slop
 * @member UpX
 * @member UpY
 * @member UpZ
 * @member RightHanded
 * @member Interpolate
 * @member Bodies
 * @member MovingBodies
 * @member MaxBodies
 * @member Constraints
 * @member StepMs
 * @member Threads
 * @enum_end
 */

/**
 * @enum_partial JoltBodyParam
 * @member Type
 * @member User
 * @member Shape
 * @member World
 * @member Slot
 * @member Layer
 * @member Mask
 * @member Group
 * @member Sensor
 * @member Events
 * @member Friction
 * @member Bounce
 * @member Mass
 * @member InertiaScale
 * @member GravityScale
 * @member LinearDamping
 * @member AngularDamping
 * @member MaxSpeed
 * @member MaxTurnSpeed
 * @member Awake
 * @member AllowSleep
 * @member Enabled
 * @member Bullet
 * @member LockX
 * @member LockY
 * @member LockZ
 * @member LockTurnX
 * @member LockTurnY
 * @member LockTurnZ
 * @member ForceX
 * @member ForceY
 * @member ForceZ
 * @member TorqueX
 * @member TorqueY
 * @member TorqueZ
 * @member SurfaceX
 * @member SurfaceY
 * @member SurfaceZ
 * @member SurfaceTurn
 * @member InternalEdges
 * @member Gyroscopic
 * @member X
 * @member Y
 * @member Z
 * @member CenterX
 * @member CenterY
 * @member CenterZ
 * @member Speed
 * @member VelocityX
 * @member VelocityY
 * @member VelocityZ
 * @member TurnX
 * @member TurnY
 * @member TurnZ
 * @member ScaleX
 * @member ScaleY
 * @member ScaleZ
 * @member Pressure
 * @member Iterations
 * @member VertexRadius
 * @enum_end
 */

/**
 * @enum_partial JoltShapeParam
 * @member Type
 * @member Density
 * @member Mass
 * @member Volume
 * @member Triangles
 * @member Parts
 * @member Bytes
 * @member InnerRadius
 * @enum_end
 */

/**
 * @enum_partial JoltConstraintParam
 * @member Type
 * @member User
 * @member World
 * @member BodyA
 * @member BodyB
 * @member Enabled
 * @member Collide
 * @member Min
 * @member Max
 * @member LimitFrequency
 * @member LimitDamping
 * @member Friction
 * @member Motor
 * @member MotorSpeed
 * @member MotorTarget
 * @member MotorFrequency
 * @member MotorDamping
 * @member MotorForce
 * @member Value
 * @member Force
 * @member Torque
 * @member BreakForce
 * @member BreakTorque
 * @member Ratio
 * @member Priority
 * @member VelocityIterations
 * @member PositionIterations
 * @enum_end
 */

/**
 * @enum_partial JoltCharacterParam
 * @member X
 * @member Y
 * @member Z
 * @member VelocityX
 * @member VelocityY
 * @member VelocityZ
 * @member Speed
 * @member Ground
 * @member GroundNormalX
 * @member GroundNormalY
 * @member GroundNormalZ
 * @member GroundBody
 * @member AirTime
 * @member Height
 * @member Radius
 * @member User
 * @member Slot
 * @member World
 * @member Body
 * @member Layer
 * @member Mask
 * @member Group
 * @member Events
 * @member Enabled
 * @member MaxSlope
 * @member StepHeight
 * @member StickDistance
 * @member Mass
 * @member Strength
 * @member GravityScale
 * @member Acceleration
 * @member AirAcceleration
 * @member JumpSpeed
 * @member CoyoteTime
 * @member JumpBuffer
 * @member Jumps
 * @member MaxFallSpeed
 * @member Angle
 * @member Pushable
 * @member Fly
 * @enum_end
 */

/**
 * @enum_partial JoltVehicleParam
 * @member Type
 * @member Body
 * @member Wheels
 * @member User
 * @member Enabled
 * @member Torque
 * @member MinRpm
 * @member MaxRpm
 * @member EngineInertia
 * @member Gears
 * @member FirstGear
 * @member LastGear
 * @member ReverseGear
 * @member FinalDrive
 * @member Automatic
 * @member Gear
 * @member ShiftUpRpm
 * @member ShiftDownRpm
 * @member ClutchStrength
 * @member LimitedSlip
 * @member MaxTilt
 * @member AntiRoll
 * @member MaxLean
 * @member LeanStrength
 * @member LeanDamping
 * @member Rpm
 * @member Speed
 * @member WheelsOnGround
 * @member CastRadius
 * @enum_end
 */

/**
 * @enum_partial JoltWheelParam
 * @member X
 * @member Y
 * @member Z
 * @member Radius
 * @member Width
 * @member SuspensionMin
 * @member SuspensionMax
 * @member SuspensionFrequency
 * @member SuspensionDamping
 * @member MaxSteer
 * @member Drive
 * @member Brake
 * @member HandBrake
 * @member Grip
 * @member SideGrip
 * @member Inertia
 * @member Slot
 * @member CasterAngle
 * @member OnGround
 * @member GroundBody
 * @member Rotation
 * @member Steer
 * @member Suspension
 * @member Rpm
 * @member Slip
 * @member SideSlip
 * @member GroundX
 * @member GroundY
 * @member GroundZ
 * @enum_end
 */

/**
 * @enum_partial JoltRagdollParam
 * @member Mass
 * @member SwingY
 * @member SwingZ
 * @member TwistMin
 * @member TwistMax
 * @member AnchorX
 * @member AnchorY
 * @member AnchorZ
 * @member AxisX
 * @member AxisY
 * @member AxisZ
 * @member Friction
 * @member Strength
 * @member Slot
 * @enum_end
 */

/**
 * @enum_partial JoltSoftParam
 * @member Stretch
 * @member Shear
 * @member Bend
 * @member KeepVolume
 * @member LongRange
 * @member Vertices
 * @member Triangles
 * @enum_end
 */

