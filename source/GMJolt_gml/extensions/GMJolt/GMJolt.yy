{
  "$GMExtension": "",
  "%Name": "GMJolt",
  "androidactivityinject": null,
  "androidclassname": "GMJolt",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMJolt",
  "copyToTargets": -1,
  "description": "Jolt Physics: 3D physics",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMJolt.ext",
      "final": "jolt_destroy_all",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__jolt_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__jolt_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_is_valid",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_is_valid",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_is_valid",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_handle_kind",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} handle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_handle_kind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_handle_kind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_destroy_all",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_destroy_all",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_destroy_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_set_units",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} units_per_metre\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_set_units",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_set_units",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_get_units",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_get_units",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_get_units",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_set_threads",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} threads\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_set_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_set_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_get_threads",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_get_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_get_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_create",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} gravity_x\n@param {Real} gravity_y\n@param {Real} gravity_z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_create_def",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_create_def",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_create_def",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_update",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_update_begin",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_update_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_update_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_update_step",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_update_step",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_update_step",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_step",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_step",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_step",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_optimize",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_optimize",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_optimize",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_write_matrices",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_write_matrices",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_write_matrices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_count_moved",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_count_moved",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_count_moved",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_read_moved",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_read_moved",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_read_moved",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_on_contact",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_on_contact",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_on_contact",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_count_events",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_count_events",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_count_events",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_read_events",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_read_events",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_read_events",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_wake",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_wake",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_wake",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_explode",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@param {Real} speed\n@param {Real} lift\n@param {Real} mask\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_explode",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_explode",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_hash",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {String}",
          "externalName": "__EXT_NATIVE__jolt_world_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_world_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} world\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_world_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_save",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_save",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_save",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_world_restore",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_world_restore",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_world_restore",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_state_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_state_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_state_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_state_count_bytes",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} state\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_state_count_bytes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_state_count_bytes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_state_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_state_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_state_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_state_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_state_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_state_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_box",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} depth\n@param {Real} height\n@param {Real} corner\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_sphere",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} radius\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_sphere",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_sphere",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_capsule",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} height\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_capsule",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_capsule",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_tapered_capsule",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius_bottom\n@param {Real} radius_top\n@param {Real} height\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_tapered_capsule",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_tapered_capsule",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_cylinder",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} height\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_cylinder",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_cylinder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_tapered_cylinder",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} radius_bottom\n@param {Real} radius_top\n@param {Real} height\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_tapered_cylinder",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_tapered_cylinder",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_plane",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} nx\n@param {Real} ny\n@param {Real} nz\n@param {Real} distance\n@param {Real} size\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_plane",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_plane",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_create_hull",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_hull",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_create_hull",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_create_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_create_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_create_heightfield",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_heightfield",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_create_heightfield",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_create_blocks",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_blocks",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_create_blocks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_heightfield_set",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_heightfield_set",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_heightfield_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_heightfield_get",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_heightfield_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_heightfield_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_compound",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_compound",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_compound",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_compound_add",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} compound\n@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@param {Real} user\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_compound_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_compound_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_moved",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_moved",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_moved",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_scaled",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} sx\n@param {Real} sy\n@param {Real} sz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_scaled",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_scaled",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_create_centered",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_create_centered",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_create_centered",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} shape\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_count_bytes",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_count_bytes",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_count_bytes",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_write",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_write",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_write",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_shape_count_vertices",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_count_vertices",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_shape_count_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shape_write_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shape_write_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shape_write_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_create",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} shape\n@param {Real} type\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_create_def",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_create_def",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_create_def",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_create_many",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_create_many",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_create_many",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} body\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_transform",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_transform",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_transform",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_center",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_center",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_center",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_bounds",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_position",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_position",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_rotation",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_rotation",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_rotation",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_quaternion",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} qx\n@param {Real} qy\n@param {Real} qz\n@param {Real} qw\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_quaternion",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_quaternion",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_move_to",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_move_to",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_move_to",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_velocity",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_velocity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_velocity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_add_velocity",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_add_velocity",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_add_velocity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_turn",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_turn",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_turn",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_velocity",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_velocity",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_velocity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_turn",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_turn",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_turn",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_get_point_velocity",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_get_point_velocity",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_get_point_velocity",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_impulse",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_impulse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_impulse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_impulse_at",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} px\n@param {Real} py\n@param {Real} pz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_impulse_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_impulse_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_turn_impulse",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_turn_impulse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_turn_impulse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_force",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_force",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_force",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_force_at",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} px\n@param {Real} py\n@param {Real} pz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_force_at",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_force_at",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_torque",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_torque",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_torque",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_float",
          "argCount": 14,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} nx\n@param {Real} ny\n@param {Real} nz\n@param {Real} buoyancy\n@param {Real} drag\n@param {Real} turn_drag\n@param {Real} flow_x\n@param {Real} flow_y\n@param {Real} flow_z\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_float",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_float",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_to_world",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_to_world",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_to_world",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_to_local",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_to_local",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_to_local",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_is_touching",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} body_b\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_is_touching",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_is_touching",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_body_read_touching",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_read_touching",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_body_read_touching",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_body_set_collision",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} body_b\n@param {Real} collide\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_body_set_collision",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_body_set_collision",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_fixed",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_fixed",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_fixed",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_point",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_point",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_point",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_distance",
          "argCount": 10,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} minimum\n@param {Real} maximum\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_distance",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_distance",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_hinge",
          "argCount": 10,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} ax\n@param {Real} ay\n@param {Real} az\n@param {Real} minimum\n@param {Real} maximum\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_hinge",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_hinge",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_slider",
          "argCount": 10,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} ax\n@param {Real} ay\n@param {Real} az\n@param {Real} minimum\n@param {Real} maximum\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_slider",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_slider",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_cone",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} ax\n@param {Real} ay\n@param {Real} az\n@param {Real} angle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_cone",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_cone",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_swing_twist",
          "argCount": 12,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} ax\n@param {Real} ay\n@param {Real} az\n@param {Real} swing_y\n@param {Real} swing_z\n@param {Real} twist_min\n@param {Real} twist_max\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_swing_twist",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_swing_twist",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_six_dof",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_six_dof",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_six_dof",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_pulley",
          "argCount": 15,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} a\n@param {Real} b\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} fixed_x1\n@param {Real} fixed_y1\n@param {Real} fixed_z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} fixed_x2\n@param {Real} fixed_y2\n@param {Real} fixed_z2\n@param {Real} ratio\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_pulley",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_pulley",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_gear",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} hinge_a\n@param {Real} hinge_b\n@param {Real} ratio\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_gear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_gear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_create_rack",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} hinge\n@param {Real} slider\n@param {Real} ratio\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_rack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_create_rack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_constraint_create_path",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_create_path",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_constraint_create_path",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} constraint\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_get_axis",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} axis\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_get_axis",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_get_axis",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_set_axis",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} axis\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_set_axis",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_set_axis",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_constraint_set_target",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_set_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_constraint_set_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_constraint_get_position",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} constraint\n@param {Real} which\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_constraint_get_position",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_constraint_get_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_character_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_character_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} character\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_move",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_move",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_move",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_jump",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} character\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_jump",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_jump",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_cut_jump",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} factor\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_cut_jump",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_cut_jump",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_push",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_push",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_push",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_teleport",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_teleport",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_teleport",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_character_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} character\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_character_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_character_get_position",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} character\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_get_position",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_character_get_position",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_character_read_contacts",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_character_read_contacts",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_character_read_contacts",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} type\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} vehicle\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_add_wheel",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@param {Real} width\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_add_wheel",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_add_wheel",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_wheel_get",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} wheel\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_wheel_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_wheel_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_wheel_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} wheel\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_wheel_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_wheel_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_vehicle_drive",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} vehicle\n@param {Real} forward\n@param {Real} right\n@param {Real} brake\n@param {Real} hand_brake\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_drive",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_vehicle_drive",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_vehicle_write_wheels",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_vehicle_write_wheels",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_vehicle_write_wheels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_create",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_create_human",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} height\n@param {Real} mass\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_create_human",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_create_human",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_add",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} parent\n@param {Real} shape\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_add",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} part\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} def\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_get_shape",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_get_shape",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_get_shape",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_def_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} def\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_def_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_def_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_create",
          "argCount": 11,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} def\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@param {Real} layer\n@param {Real} mask\n@param {Real} first_slot\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} ragdoll\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} ragdoll\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_get_body",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} ragdoll\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_get_body",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_get_body",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_get_constraint",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} ragdoll\n@param {Real} part\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_get_constraint",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_get_constraint",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_ragdoll_set_pose",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_set_pose",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_ragdoll_set_pose",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_ragdoll_follow_pose",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_follow_pose",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_ragdoll_follow_pose",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_ragdoll_read_pose",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_read_pose",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_ragdoll_read_pose",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} ragdoll\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_ragdoll_impulse",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} ragdoll\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_ragdoll_impulse",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_ragdoll_impulse",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_create_cloth",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} columns\n@param {Real} rows\n@param {Real} cell\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_create_cloth",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_create_cloth",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_create_ball",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} radius\n@param {Real} detail\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_create_ball",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_create_ball",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_create_cube",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} cells\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_create_cube",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_create_cube",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_soft_def_create_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_create_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_soft_def_create_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_pin",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} vertex\n@param {Real} mass\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_pin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_pin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_set",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} param\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_get",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} def\n@param {Real} param\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_def_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} def\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_def_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_def_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_create",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} def\n@param {Real} mass\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} rx\n@param {Real} ry\n@param {Real} rz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_count_vertices",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} body\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_count_vertices",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_count_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_soft_write_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_write_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_soft_write_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_soft_get_vertex",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} vertex\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_get_vertex",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_soft_get_vertex",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_move_vertex",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} vertex\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_move_vertex",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_move_vertex",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_soft_wind",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} body\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} seconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_soft_wind",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_soft_wind",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_raycast_all",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_raycast_all",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_raycast_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_raycast_many",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_raycast_many",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_raycast_many",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shapecast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shapecast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shapecast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_shapecast_all",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_shapecast_all",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_shapecast_all",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_overlap",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_overlap",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_overlap",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_overlap_sphere",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_overlap_sphere",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_overlap_sphere",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_overlap_box",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_overlap_box",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_overlap_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_overlap_point",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_overlap_point",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_overlap_point",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_debug_build",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} flags\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} distance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_debug_build",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_debug_build",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "jolt_debug_count_lines",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_debug_count_lines",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "jolt_debug_count_lines",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_debug_read_triangles",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_debug_read_triangles",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_debug_read_triangles",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__jolt_debug_read_lines",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__jolt_debug_read_lines",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__jolt_debug_read_lines",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMJolt_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMJolt_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMJolt_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMJolt_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMJolt_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMJolt_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMJolt.js",
          "name": "GMJolt.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMJolt.dll",
          "name": "GMJolt.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMJolt.dylib",
          "name": "libGMJolt.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMJolt.so",
          "name": "libGMJolt.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMJolt.xcframework",
      "embed": 0,
      "name": "GMJolt.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMJolt",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMJolt",
    "path": "folders/GMJolt.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}