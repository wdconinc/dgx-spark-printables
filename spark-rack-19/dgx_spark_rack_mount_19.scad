/*
 * 19-inch, 2U rack mount for NVIDIA DGX Spark / GB10 systems, printed as two
 * mirrored halves that bolt together at the rack centerline.
 *
 * Derived from ../spark-rack-10/dgx_spark_rack_mount.scad. Each half carries
 * the same device bay, square-channel floor, back stoppers and two 80 mm fan
 * openings as the 10-inch design, so one 19-inch mount holds up to two
 * devices side by side. A "blank" half (panel plus joint wall only) turns the
 * mount into a single-device 19-inch panel.
 *
 * The joint: each holder's inner side wall sits flush with the center edge of
 * its half-panel. The two inner walls meet back to back and form a 10 mm
 * spine that is bolted through with M4 hardware along the panel and floor.
 *
 * Axes in the assembled model:
 *   X = rack width, Y = front-to-rear depth, Z = rack height.
 * The left half spans X = 0 .. half_width with its rack ear at X = 0; the right
 * half is its mirror image about X = half_width.
 *
 * Print orientation (print_orientation):
 *   face_down   - front face on the bed (+Y up), as for the 10-inch model.
 *                 241.3 x 88 mm footprint, 187.4 mm tall; both halves fit on
 *                 one 256 mm plate. Round panel holes, best front finish;
 *                 rails and back stoppers need supports.
 *   flat_bottom - floor on the bed (+Z up), as assembled. 241.3 x 187.4 mm
 *                 footprint, 88 mm tall; one half per plate. Shorter print,
 *                 only the fan-opening tops need supports.
 * The only geometry that depends on it is the joint bolt holes, which are
 * teardrop-shaped with their tip pointing up in the chosen orientation.
 * Parts are always exported in the assembled (model) orientation; rotate them
 * in the slicer, or use the matching 3MF project.
 *
 * All dimensions are millimetres.
 */

part = "assembly"; // [assembly,demo,left_half,right_half,left_blank_half,right_blank_half,left_fan_support_enforcer,right_fan_support_enforcer]
// Composition of the assembly/demo views.
left_half_type = "holder"; // [holder,blank]
right_half_type = "holder"; // [holder,blank]
selected_part = is_undef(part_override) ? part : part_override;
print_orientation = "face_down"; // [face_down,flat_bottom]

// EIA-310 19-inch rack: 482.6 mm panel, 465.1 mm hole spacing, 450 mm minimum
// clear opening between the rails.
rack_panel_width = 482.6;
rack_opening_width = 450;
rack_hole_horizontal_spacing_nominal = 465.1;
rack_rail_clearance = 1;

half_width = rack_panel_width / 2;
front_panel_height = 88;
front_panel_thickness = 5;
front_panel_corner_radius = 5;

// M6/FDM-friendly rack slots using the standard 2U outer-hole spacing.
rack_holes_enabled = true;
rack_hole_diameter = 7;
rack_hole_width = 10;
rack_hole_vertical_spacing = 76.2;
rack_hole_standard_pitch = 15.875;
rack_hole_center_x =
    (rack_panel_width - rack_hole_horizontal_spacing_nominal) / 2;
rack_rail_inner_x = (rack_panel_width - rack_opening_width) / 2;
rack_hole_bottom_z =
    (front_panel_height - rack_hole_vertical_spacing) / 2;
rack_hole_top_z = rack_hole_bottom_z + rack_hole_vertical_spacing;
rack_hole_zs = [
    rack_hole_bottom_z,
    rack_hole_bottom_z + 2 * rack_hole_standard_pitch,
    rack_hole_top_z - 2 * rack_hole_standard_pitch,
    rack_hole_top_z
];

// DGX Spark envelope and holder clearances, unchanged from the 10-inch mount.
device_width = 150;
device_depth = 150;
device_height = 50.5;
width_clearance = 10.5;
depth_clearance = 5.5;

wall = 5;
floor_thickness = 5;
floor_channel_width = 20;
floor_support_width = 20;
floor_support_front_setback = 20;
floor_support_rear_setback = 20;
back_stopper_thickness = 3;
back_stopper_width = 10;
back_stopper_extra_height = 10;
back_stopper_corner_radius = 2;
wall_top_flat_depth = 20;
wall_profile_corner_radius = 5;
wall_profile_corner_segments = 12;
front_wall_outward_extension = 1;

// Small ventilation slots in the panel between the rack rail and the holder.
vent_slot_angle = 45;
vent_slot_length = 10;
vent_slot_width = 5;
vent_slot_minimum_web = 3;
front_slot_edge_margin_z = 5;
front_slot_rail_margin = 2;
front_slot_wall_clearance = 0;
front_slot_columns_per_wing = 4;
front_slot_minimum_web_x = 1.5;
// Blank halves get the same slot pattern across the whole open panel.
blank_slots_enabled = true;

// Two standard 80 mm fans per half with a 2 mm gap between their frames.
fan_size = 80;
fan_center_spacing = 82;
fan_opening_diameter = 66.4;
fan_mount_hole_spacing = 71.5;
fan_mount_hole_diameter = 4.5;
fan_depth = 25;
fan_device_clearance = 2;

// Center joint: M4 bolts, washers and nuts through the two inner side walls.
joint_bolt_hole_diameter = 4.5;
joint_bolt_head_clearance_diameter = 9; // M4 washer / head footprint
joint_bolt_edge_web = 2;
joint_floor_bolt_inset = 15; // from device front/rear in the floor row
// Blank halves: the joint wall gets an L-shaped base strip for stiffness.
blank_joint_floor_width = 20;

// Fan-demo geometry; these dimensions do not alter the printable mount.
fan_frame_hole_diameter = 4.3;
fan_demo_airflow_diameter = 77;
fan_demo_corner_radius = 3;
fan_demo_hub_diameter = 26;
fan_demo_blade_count = 7;
fan_demo_rotor_thickness = 3;
demo_device_enabled = true;
demo_fans_enabled = true;
demo_rails_enabled = true;
demo_rail_depth = 20;
demo_rail_thickness = 2;

join_overlap = min(0.1, front_panel_thickness / 2);
floor_panel_overlap = 2;

$fn = 64;

// --- Derived holder geometry (as in the 10-inch model) ---------------------
floor_width = device_width +
              2 * (width_clearance + front_wall_outward_extension);
device_front_offset = fan_depth + fan_device_clearance;
holder_depth = device_front_offset + device_depth + depth_clearance;
floor_depth = device_depth + depth_clearance;
device_support_z = floor_thickness;
fan_center_z = max(front_panel_height / 2,
                   floor_thickness + fan_size / 2);
holder_z = fan_center_z - device_support_z - device_height / 2;
device_support_top_z = holder_z + device_support_z;
floor_support_top_z = device_support_top_z;
back_stopper_top_z = floor_support_top_z + back_stopper_extra_height;
floor_support_count = floor(
    (floor_width + floor_channel_width) /
    (floor_support_width + floor_channel_width));
floor_pattern_width =
    floor_support_count * floor_support_width +
    (floor_support_count - 1) * floor_channel_width;
floor_side_channel_width = (floor_width - floor_pattern_width) / 2;

wall_base_z = 0;
holder_height = front_panel_height - wall_base_z;
wall_rear_height =
    device_support_top_z + device_height / 4 - wall_base_z;
wall_plateau_start_y =
    wall_top_flat_depth + 2 * wall_profile_corner_radius;

holder_outer_width = floor_width + 2 * wall;
// The holder's inner wall is flush with the joint edge of the half-panel.
holder_x = half_width - holder_outer_width;
holder_center_x = holder_x + holder_outer_width / 2;
floor_x = holder_x + wall;
actual_width_clearance = (floor_width - device_width) / 2;
holder_y = front_panel_thickness - join_overlap;
device_y = holder_y + device_front_offset;
floor_y = device_y;
floor_support_y = floor_y + floor_support_front_setback;
floor_support_depth =
    device_depth - floor_support_front_setback -
    floor_support_rear_setback;
base_floor_y = front_panel_thickness - floor_panel_overlap;
base_floor_depth = floor_y + floor_depth - base_floor_y;
back_stopper_y =
    base_floor_y + base_floor_depth - back_stopper_thickness;
back_stopper_xs = [for (i = [floor(floor_support_count / 2) - 1,
                             floor(floor_support_count / 2)])
    floor_x + floor_side_channel_width +
    i * (floor_support_width + floor_channel_width) +
    (floor_support_width - back_stopper_width) / 2
];
fan_center_xs = [
    holder_center_x - fan_center_spacing / 2,
    holder_center_x + fan_center_spacing / 2
];
joint_wall_x = half_width - wall;
fan_wall_gap = joint_wall_x - (fan_center_xs[1] + fan_size / 2);

// --- Joint bolt pattern ([y, z] on the inner wall) -------------------------
// Two bolts in the full-height front section (between the fan frame and the
// wall) tie the panel halves together top and middle; three bolts in the
// floor-side channel, below the device, tie the trays together.
joint_front_bolt_y = holder_y +
    (wall_top_flat_depth + wall_profile_corner_radius) / 2 +
    join_overlap;
joint_floor_bolt_z = wall_base_z +
    (floor_thickness + floor_support_top_z) / 2;
joint_bolts = [
    [joint_front_bolt_y, fan_center_z],
    [joint_front_bolt_y, front_panel_height - joint_bolt_head_clearance_diameter / 2 -
                         joint_bolt_edge_web - 3],
    [device_y + joint_floor_bolt_inset, joint_floor_bolt_z],
    [device_y + device_depth / 2, joint_floor_bolt_z],
    [device_y + device_depth - joint_floor_bolt_inset, joint_floor_bolt_z]
];

// --- Vent-slot geometry -----------------------------------------------------
vent_slot_projected_x =
    (vent_slot_length - vent_slot_width) *
    abs(cos(vent_slot_angle)) + vent_slot_width;
vent_slot_projected_z =
    (vent_slot_length - vent_slot_width) *
    abs(sin(vent_slot_angle)) + vent_slot_width;
front_slot_count_z = floor(
    (front_panel_height - 2 * front_slot_edge_margin_z +
     vent_slot_minimum_web) /
    (vent_slot_projected_z + vent_slot_minimum_web));
front_slot_pitch_z =
    (front_panel_height - 2 * front_slot_edge_margin_z -
     vent_slot_projected_z) /
    (front_slot_count_z - 1);
front_slot_first_x =
    rack_rail_inner_x + front_slot_rail_margin + vent_slot_projected_x / 2;
front_slot_last_x =
    holder_x - front_slot_wall_clearance - vent_slot_projected_x / 2;
front_slot_pitch_x = front_slot_columns_per_wing > 1
    ? (front_slot_last_x - front_slot_first_x) /
      (front_slot_columns_per_wing - 1)
    : 0;
wing_slot_xs = [for (i = [0 : front_slot_columns_per_wing - 1])
    front_slot_first_x + i * front_slot_pitch_x];
blank_slot_last_x =
    joint_wall_x - front_slot_wall_clearance - vent_slot_projected_x / 2;
blank_slot_xs = [for (x = [front_slot_first_x :
                          front_slot_pitch_x : blank_slot_last_x]) x];

// --- Checks -----------------------------------------------------------------
assert(abs(2 * half_width - rack_panel_width) < 0.001,
       "Halves do not add up to the 19-inch panel width");
assert(holder_x >= rack_rail_inner_x + rack_rail_clearance,
       "Holder collides with the 19-inch rack rail");
assert(actual_width_clearance >= width_clearance,
       "Holder does not retain the minimum device side clearance");
assert(rack_hole_center_x - rack_hole_width / 2 >= rack_hole_diameter / 2 &&
       rack_hole_center_x + rack_hole_width / 2 <= rack_rail_inner_x,
       "Rack slots cross the panel edge or the rail opening");
assert(fan_center_xs[0] - fan_size / 2 >= floor_x &&
       fan_center_xs[1] + fan_size / 2 <= floor_x + floor_width &&
       fan_center_z - fan_size / 2 >= floor_thickness &&
       fan_center_z + fan_size / 2 <= front_panel_height,
       "The two fan footprints do not fit inside the holder bay");
assert(floor_support_count > 0 && floor_side_channel_width >= 0 &&
       floor_support_top_z > floor_thickness,
       "Square-channel floor does not fit the holder");
assert(back_stopper_y >= device_y + device_depth &&
       back_stopper_top_z <= wall_base_z + wall_rear_height,
       "Back stopper conflicts with the device or side-wall height");
assert(2 * wall_profile_corner_radius < holder_height - wall_rear_height &&
       wall_plateau_start_y < holder_depth,
       "Wall profile does not fit");
assert(front_slot_columns_per_wing > 0 &&
       front_slot_last_x >= front_slot_first_x &&
       (front_slot_columns_per_wing == 1 ||
        front_slot_pitch_x >=
            vent_slot_projected_x + front_slot_minimum_web_x),
       "Wing vent slots do not fit between the rack rail and the holder");
for (b = joint_bolts) {
    local_y = b[0] - holder_y;
    wall_top = local_y <= wall_top_flat_depth
        ? holder_height
        : (local_y >= wall_plateau_start_y ? wall_rear_height : 0);
    assert(b[1] - joint_bolt_head_clearance_diameter / 2 >= wall_base_z &&
           b[1] + joint_bolt_hole_diameter / 2 + joint_bolt_edge_web <=
               wall_base_z + wall_top &&
           b[0] - joint_bolt_head_clearance_diameter / 2 >=
               front_panel_thickness &&
           b[0] + joint_bolt_head_clearance_diameter / 2 <=
               holder_y + holder_depth,
           str("Joint bolt at ", b, " does not fit within the joint wall"));
    // Floor-row nuts/heads must stay in the side channel below the device.
    if (local_y > device_front_offset)
        assert(b[1] + joint_bolt_head_clearance_diameter / 2 <=
                   device_support_top_z + 1 ||
               joint_bolt_head_clearance_diameter / 2 <=
                   actual_width_clearance,
               str("Joint bolt at ", b, " intrudes into the device"));
}
assert(print_orientation == "face_down" ||
       print_orientation == "flat_bottom",
       "print_orientation must be face_down or flat_bottom");
assert(fan_wall_gap >= 4,
       "Too little room between fan frame and joint wall for nut/bolt head");

// --- 2D helpers -------------------------------------------------------------
module rounded_rectangle_2d(width, height, radius) {
    hull()
        for (x = [radius, width - radius])
            for (y = [radius, height - radius])
                translate([x, y])
                    circle(r = radius, $fn = 64);
}

// Rounded on the ear side only; the joint edge (x = width) stays square so the
// two halves butt into one continuous panel.
module half_panel_outline_2d(width, height, radius) {
    hull() {
        for (y = [radius, height - radius])
            translate([radius, y])
                circle(r = radius, $fn = 64);
        translate([width - radius, 0])
            square([radius, height]);
    }
}

module vent_slot_2d(length = vent_slot_length,
                    width = vent_slot_width) {
    center_offset = (length - width) / 2;
    hull()
        for (x = [-center_offset, center_offset])
            translate([x, 0])
                circle(d = width, $fn = 32);
}

// Teardrop with its tip toward +2D-y.
module teardrop_2d(d) {
    r = d / 2;
    intersection() {
        hull() {
            circle(d = d, $fn = 32);
            rotate(45) square(r);
        }
        translate([-r, -r]) square([d, d + r * 0.25]);
    }
}

// --- Front panel ------------------------------------------------------------
module front_through_hole(x, z, diameter) {
    translate([x, -0.1, z])
        rotate([-90, 0, 0])
            cylinder(h = front_panel_thickness + 0.2, d = diameter);
}

module rack_hole(slot_center_x, z) {
    half_travel = (rack_hole_width - rack_hole_diameter) / 2;
    hull()
        for (cap_x = [slot_center_x - half_travel,
                      slot_center_x + half_travel])
            front_through_hole(cap_x, z, rack_hole_diameter);
}

module fan_cutouts() {
    mount_offset = fan_mount_hole_spacing / 2;
    for (fan_x = fan_center_xs) {
        front_through_hole(fan_x, fan_center_z, fan_opening_diameter);
        for (dx = [-mount_offset, mount_offset])
            for (dz = [-mount_offset, mount_offset])
                front_through_hole(fan_x + dx, fan_center_z + dz,
                                   fan_mount_hole_diameter);
    }
}

module slot_grid_2d(slot_xs) {
    for (slot_x = slot_xs)
        for (iz = [1 : front_slot_count_z - 2])
            translate([slot_x,
                       front_slot_edge_margin_z +
                           vent_slot_projected_z / 2 +
                           iz * front_slot_pitch_z])
                rotate(-vent_slot_angle)
                    vent_slot_2d();
}

module front_slot_cutouts(slot_xs) {
    translate([0, front_panel_thickness + 0.1, 0])
        rotate([90, 0, 0])
            linear_extrude(height = front_panel_thickness + 0.2)
                slot_grid_2d(slot_xs);
}

module front_panel_blank() {
    translate([0, front_panel_thickness, 0])
        rotate([90, 0, 0])
            linear_extrude(height = front_panel_thickness)
                half_panel_outline_2d(half_width, front_panel_height,
                                      front_panel_corner_radius);
}

module half_front_panel(with_fans = true) {
    difference() {
        front_panel_blank();

        if (with_fans) {
            front_slot_cutouts(wing_slot_xs);
            fan_cutouts();
        } else if (blank_slots_enabled) {
            front_slot_cutouts(blank_slot_xs);
        }

        if (rack_holes_enabled)
            for (z = rack_hole_zs)
                rack_hole(rack_hole_center_x, z);
    }
}

// --- Holder -----------------------------------------------------------------
module square_channel_floor() {
    translate([floor_x, base_floor_y, wall_base_z])
        cube([floor_width, base_floor_depth, floor_thickness]);
    for (i = [0 : floor_support_count - 1])
        translate([floor_x + floor_side_channel_width +
                       i * (floor_support_width + floor_channel_width),
                   floor_support_y, wall_base_z])
            cube([floor_support_width, floor_support_depth,
                  floor_support_top_z - wall_base_z]);
}

module rounded_step_side_wall(width, depth, height, plateau_height,
                              top_flat_depth, corner_radius,
                              corner_segments) {
    step_x = top_flat_depth + corner_radius;
    lower_corner_center_x = top_flat_depth + 2 * corner_radius;
    rear_corner_center_x = depth - corner_radius;
    points = concat(
        [[0, 0], [depth, 0], [depth, plateau_height - corner_radius]],
        [for (i = [1 : corner_segments])
            let(a = i * 90 / corner_segments)
                [rear_corner_center_x + corner_radius * cos(a),
                 plateau_height - corner_radius + corner_radius * sin(a)]],
        [[lower_corner_center_x, plateau_height]],
        [for (i = [1 : corner_segments])
            let(a = -90 - i * 90 / corner_segments)
                [lower_corner_center_x + corner_radius * cos(a),
                 plateau_height + corner_radius + corner_radius * sin(a)]],
        [[step_x, height - corner_radius]],
        [for (i = [1 : corner_segments])
            let(a = i * 90 / corner_segments)
                [top_flat_depth + corner_radius * cos(a),
                 height - corner_radius + corner_radius * sin(a)]],
        [[0, height]]
    );
    rotate([90, 0, 90])
        linear_extrude(height = width)
            polygon(points);
}

module side_wall_at(x) {
    translate([x, holder_y, wall_base_z])
        rounded_step_side_wall(
            wall, holder_depth, holder_height, wall_rear_height,
            wall_top_flat_depth, wall_profile_corner_radius,
            wall_profile_corner_segments);
}

module back_stopper() {
    for (stopper_x = back_stopper_xs)
        translate([stopper_x, back_stopper_y + back_stopper_thickness,
                   wall_base_z])
            rotate([90, 0, 0])
                linear_extrude(height = back_stopper_thickness)
                    rounded_rectangle_2d(
                        back_stopper_width,
                        back_stopper_top_z - wall_base_z,
                        back_stopper_corner_radius);
}

module joint_bolt_holes() {
    for (b = joint_bolts)
        translate([joint_wall_x - 0.1, b[0], b[1]])
            rotate([0, 90, 0])
                linear_extrude(height = wall + 0.2)
                    // In this frame 2D +y is model +Y and 2D -x is model +Z:
                    // point the tip up for the selected print orientation.
                    rotate(print_orientation == "flat_bottom" ? 90 : 0)
                        teardrop_2d(joint_bolt_hole_diameter);
}

module holder() {
    square_channel_floor();
    side_wall_at(holder_x);
    side_wall_at(joint_wall_x);
    back_stopper();
}

// --- Halves -----------------------------------------------------------------
module holder_half() {
    difference() {
        union() {
            half_front_panel(with_fans = true);
            holder();
        }
        joint_bolt_holes();
    }
}

// Panel, joint wall and an L-shaped base strip; no device bay.
module blank_half() {
    difference() {
        union() {
            half_front_panel(with_fans = false);
            side_wall_at(joint_wall_x);
            translate([joint_wall_x - blank_joint_floor_width + join_overlap,
                       base_floor_y, wall_base_z])
                cube([blank_joint_floor_width,
                      holder_y + holder_depth - base_floor_y,
                      floor_thickness]);
        }
        joint_bolt_holes();
    }
}

module half(type = "holder") {
    if (type == "blank") blank_half(); else holder_half();
}

module mirror_to_right() {
    translate([2 * half_width, 0, 0])
        mirror([1, 0, 0])
            children();
}

module left_half(type = "holder") { half(type); }
module right_half(type = "holder") { mirror_to_right() half(type); }

// Slicer support enforcer for flat_bottom printing: the upper half of each fan
// opening, radially oversized to take in the opening's surface but inset from
// the panel faces so the slicer keeps the supports inside the 5 mm panel.
// Load it as a "support enforcer" with automatic supports switched off.
fan_support_enforcer_margin = 0.5;
fan_support_enforcer_face_inset = 1;
module fan_support_enforcer() {
    for (fan_x = fan_center_xs)
        intersection() {
            translate([fan_x, fan_support_enforcer_face_inset, fan_center_z])
                rotate([-90, 0, 0])
                    cylinder(h = front_panel_thickness -
                                 2 * fan_support_enforcer_face_inset,
                             d = fan_opening_diameter +
                                 2 * fan_support_enforcer_margin);
            translate([fan_x - fan_size / 2, -1, fan_center_z])
                cube([fan_size, front_panel_thickness + 2, fan_size / 2]);
        }
}

module assembly() {
    left_half(left_half_type);
    right_half(right_half_type);
}

// --- Demo mockups -----------------------------------------------------------
module device_mockup() {
    color([0.12, 0.13, 0.14, 0.75])
        translate([floor_x + actual_width_clearance, device_y,
                   holder_z + device_support_z])
            cube([device_width, device_depth, device_height]);
}

module fan_frame_mockup_2d() {
    mount_offset = fan_mount_hole_spacing / 2;
    difference() {
        rounded_rectangle_2d(fan_size, fan_size, fan_demo_corner_radius);
        translate([fan_size / 2, fan_size / 2])
            circle(d = fan_demo_airflow_diameter, $fn = 96);
        for (dx = [-mount_offset, mount_offset])
            for (dz = [-mount_offset, mount_offset])
                translate([fan_size / 2 + dx, fan_size / 2 + dz])
                    circle(d = fan_frame_hole_diameter, $fn = 32);
    }
}

module fan_rotor_mockup_2d() {
    circle(d = fan_demo_hub_diameter, $fn = 64);
    for (i = [0 : fan_demo_blade_count - 1])
        rotate(i * 360 / fan_demo_blade_count)
            hull() {
                translate([fan_demo_hub_diameter / 2 - 2, -3])
                    circle(r = 3, $fn = 32);
                translate([fan_demo_airflow_diameter / 2 - 8, 8])
                    circle(r = 5, $fn = 32);
            }
}

module fan_mockups() {
    for (fan_x = fan_center_xs) {
        color([0.07, 0.08, 0.09, 0.92])
            translate([fan_x - fan_size / 2,
                       front_panel_thickness + fan_depth,
                       fan_center_z - fan_size / 2])
                rotate([90, 0, 0])
                    linear_extrude(height = fan_depth)
                        fan_frame_mockup_2d();
        color([0.24, 0.26, 0.29, 0.96])
            translate([fan_x,
                       front_panel_thickness + fan_depth / 2 +
                           fan_demo_rotor_thickness / 2,
                       fan_center_z])
                rotate([90, 0, 0])
                    linear_extrude(height = fan_demo_rotor_thickness)
                        fan_rotor_mockup_2d();
    }
}

module rail_mockup() {
    // Front flange of a 19-inch rail behind the ear, plus a short return.
    color([0.55, 0.57, 0.60, 0.6]) {
        translate([-5, front_panel_thickness, -10])
            cube([rack_rail_inner_x + 5, demo_rail_thickness,
                  front_panel_height + 20]);
        translate([-5, front_panel_thickness, -10])
            cube([demo_rail_thickness, demo_rail_depth,
                  front_panel_height + 20]);
    }
}

module joint_bolt_mockups() {
    color([0.8, 0.7, 0.2])
        for (b = joint_bolts)
            translate([joint_wall_x - 3, b[0], b[1]])
                rotate([0, 90, 0])
                    cylinder(h = 2 * wall + 6, d = 4);
}

module half_demo(type) {
    color([0.74, 0.76, 0.80]) half(type);
    if (type == "holder") {
        if (demo_device_enabled) device_mockup();
        if (demo_fans_enabled) fan_mockups();
    }
    if (demo_rails_enabled) rail_mockup();
}

module demo() {
    half_demo(left_half_type);
    mirror_to_right() half_demo(right_half_type);
    joint_bolt_mockups();
}

echo(str("19-inch panel: 2 halves x ", half_width, " x ",
         front_panel_height, " x ", front_panel_thickness, " mm"));
echo(print_orientation == "flat_bottom"
    ? str("Half print footprint (flat bottom): ", half_width, " x ",
          holder_y + holder_depth, " mm, height ", front_panel_height, " mm")
    : str("Half print footprint (front face down): ", half_width, " x ",
          front_panel_height, " mm, height ", holder_y + holder_depth, " mm"));
echo(str("Holder bay: X ", holder_x, " .. ", half_width,
         " (", holder_outer_width, " mm, ",
         holder_x - rack_rail_inner_x, " mm clear of the rail)"));
echo(str("Fan frame to joint wall gap: ", fan_wall_gap, " mm"));
echo(str("Joint bolts (y, z): ", joint_bolts));

if (selected_part == "left_half") {
    left_half("holder");
} else if (selected_part == "right_half") {
    right_half("holder");
} else if (selected_part == "left_blank_half") {
    left_half("blank");
} else if (selected_part == "right_blank_half") {
    right_half("blank");
} else if (selected_part == "left_fan_support_enforcer") {
    fan_support_enforcer();
} else if (selected_part == "right_fan_support_enforcer") {
    mirror_to_right() fan_support_enforcer();
} else if (selected_part == "demo") {
    demo();
} else {
    assembly();
}
