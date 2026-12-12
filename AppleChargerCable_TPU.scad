// Apple charger case, two material version.
// PLA frame + cable clips, TPU corners for grip on the shiny charger.
// PLA and TPU do not bond, so every corner joint locks mechanically in 3D:
//  - dovetail tongue, locks along the wall (tangential)
//  - half thickness lap, the PLA outer skin covers the TPU tongue (radial, outward)
//  - conical pin, TPU passes through the PLA skin and flares on the outside
//    (radial, both ways)
// The side walls stay solid. The outer grip recess is deepened so the panel
// behind it is thin (flexes), and an inner stadium pad mirrors the recess
// outline to click into the charger side dimple.
// Original single material model: AppleChargerCable.scad
//
// part = "single"   : one material version (all PLA), same features, no joints
// part = "assembly" : both parts, coloured, for preview
// part = "pla"      : export this for the PLA extruder
// part = "tpu"      : export this for the TPU extruder
// Both exports share one origin, load them into the slicer as one object.

part = "assembly"; // [assembly, single, pla, tpu]

$fn = 64;

// ---- Body geometry (measured from obj_1_Body1.stl, after the -128,-125 shift)
cx = 0;          // centre of ring
cy = 5.8;
half_x = 26.4;   // outer half size in X
half_y = 25.0;   // outer half size in Y
corner_r = 13.4; // outer corner radius
h = 24.4;        // wall height

// ---- Joint parameters
split_x = half_x - corner_r;     // TPU/PLA split plane on the top/bottom walls
split_y = half_y - corner_r;     // TPU/PLA split plane on the side walls
dt_len = 4.5;    // how far each dovetail tongue reaches into the PLA
dt_neck = 4;     // tongue width at the joint line
dt_head = 7;     // tongue width at the far end (wider than neck = locks)
dt_z_tb = [6.2, 18.2];  // tongue centres (Z) on the top/bottom walls
dt_z_side = [4.5, 20];  // tongue centres (Z) on the side walls, clear of the windows
dt_gap = 0;      // clearance between PLA pocket and TPU tongue (0 for a multi material print)
pin_u = 2.8;     // pin distance from joint line, into the PLA
pin_d_in = 1.8;  // pin diameter at the lap plane
pin_d_out = 3.2; // pin diameter on the outer face (flare = radial lock)

// ---- Side panel: thin flex panel + inner pad mirroring the outer recess
win_y = 5.8;     // recess centre Y
win_z = 12.2;    // recess centre Z
win_len = 16.8;  // recess floor length (Y), measured from the STL
win_h = 9.2;     // recess floor height (Z)
inner_x = 24.4;  // inner face of the side wall
floor_x = 25.6;  // floor of the original outer recess
panel_t = 0.8;   // panel thickness left behind the recess (flexes)
bump_h = 0.8;    // inner pad height above the inner wall face
bump_dz = -1;    // move the inner pad up (+) or down (-), towards the clip base is negative
bump_taper = 0.8; // outline shrink over the pad height (0.8 over 0.8 = 45 deg, prints without support)

// Wall faces of the +Y wall (the open slot above the oval already has its own chamfer in the STL)
wall_t = 2;
y_out = cy + half_y;        // outside face of the +Y wall
y_in = y_out - wall_t;      // inside face

// ---- USB-C socket oval (through hole in the +Y wall), measured from the STL
usb_cz = 8.2;     // centre height
usb_hw = 5.5;     // half width
usb_hh = 3.1;     // half height (end radius)
usbc_out = 0.9;   // chamfer on the outside face
usbc_in = 0.6;    // chamfer on the inside face

module usb2d(g = 0) {
  hull() for (dx = [-1, 1])
    translate([dx * (usb_hw - usb_hh), usb_cz]) circle(r = usb_hh + g, $fn = 64);
}

module usb_layer(y, g) {
  translate([0, y, 0]) rotate([90, 0, 0]) linear_extrude(height = 0.01) usb2d(g);
}

module usb_chamfer() {
  hull() {
    usb_layer(y_out - usbc_out, 0);
    usb_layer(y_out + 1.5, usbc_out + 1.5);
  }
  hull() {
    usb_layer(y_in + usbc_in, 0);
    usb_layer(y_in - 1.5, usbc_in + 1.5);
  }
}

module body() {
  difference() {
    translate([-128, -125, 0]) import("obj_1_Body1.stl");
    // Remove the existing cable clip
    translate([-5, -40, 0]) cube([10, 20.5, 40]);
    usb_chamfer();
    side_recess_deepen();
  }
}

// Stadium outline (rounded slot) in the Y-Z plane, extruded along X from x0, length t
module stadium(g, x0, t) {
  rr = win_h / 2 + g;
  hull() for (dy = [-1, 1])
    translate([x0, win_y + dy * (win_len / 2 - win_h / 2), win_z])
      rotate([0, 90, 0]) cylinder(r = rr, h = t, $fn = 64);
}

// Deepen the outer recess so only panel_t remains behind it
module side_recess_deepen() {
  px = inner_x + panel_t;
  for (sw = [-1, 1]) scale([sw, 1, 1])
    hull() {
      stadium(-0.3, px, 0.01);
      stadium(0, floor_x, 0.01);
    }
}

// Inner pad, same outline as the outer recess floor
module side_pads() {
  for (sw = [-1, 1]) scale([sw, 1, 1]) translate([0, 0, bump_dz])
    hull() {
      stadium(0, inner_x, 0.3);
      stadium(-bump_taper, inner_x - bump_h, 0.01);
    }
}

module clip() {
  cube([5, 10, 2]);
  translate([-2, 0, 2]) cube([2, 10, 19]);
  translate([-0.5, 10, 1.5]) rotate([90, 0, 0]) {
    cylinder(h = 10, d = 3);
    translate([0.65, 13.5 + 6, 0]) cylinder(h = 10, d = 4);
  }
}

module clips() {
  translate([-30, 0, 0]) clip();
  translate([30, 10, 0]) rotate([0, 0, 180]) clip();
  translate([5, -23.5, 0]) rotate([0, 0, 90]) clip();
}

// Dovetail tongue profile in a 2D (u, z) plane. u runs from the joint line
// (u=0) into the PLA (u=-dt_len). Grown by g on every side.
module tongue2d(zc, g = 0) {
  polygon([
    [ g,            zc - dt_neck / 2 - g],
    [ g,            zc + dt_neck / 2 + g],
    [-dt_len - g,   zc + dt_head / 2 + g],
    [-dt_len - g,   zc - dt_head / 2 - g]
  ]);
}

// Joint in a canonical frame: wall runs along X, wall mid plane at y = 0,
// outward = +Y, PLA lies towards -X from the joint line.
module joint_local(zc, g = 0) {
  // TPU tongue, inner half of the wall (y from -3 to 0), dovetail in plan (u, z)
  rotate([90, 0, 0]) linear_extrude(height = 3) tongue2d(zc, g);
  // conical pin through the outer PLA skin, wider on the outside
  k = (pin_d_out - pin_d_in) / (wall_t / 2);
  translate([-pin_u, -0.3, zc]) rotate([-90, 0, 0])
    cylinder(h = 1.8, d1 = pin_d_in - 0.3 * k + 2 * g, d2 = pin_d_in + 1.5 * k + 2 * g, $fn = 32);
}

wall_c = half_y - 1;   // wall mid-line offset from ring centre in Y
wall_cx = half_x - 1;  // wall mid-line offset from ring centre in X

// All eight joints
module tongues(g = 0) {
  for (sx = [-1, 1], sw = [-1, 1]) {
    // top/bottom walls, joint at x = sx*split_x
    multmatrix([[sx, 0, 0, cx + sx * split_x],
                [0, sw, 0, cy + sw * wall_c],
                [0, 0, 1, 0], [0, 0, 0, 1]])
      for (zc = dt_z_tb) joint_local(zc, g);
    // side walls, joint at y = cy + sx*split_y (sx reused as the end selector)
    multmatrix([[0, sw, 0, cx + sw * wall_cx],
                [sx, 0, 0, cy + sx * split_y],
                [0, 0, 1, 0], [0, 0, 0, 1]])
      for (zc = dt_z_side) joint_local(zc, g);
  }
}

// The four corner quadrants, outside the split planes
module corner_zones() {
  for (sx = [-1, 1], sy = [-1, 1])
    translate([cx + sx * split_x, cy + sy * split_y, -1])
      translate([sx > 0 ? 0 : -50, sy > 0 ? 0 : -50, 0])
        cube([50, 50, h + 2]);
}

// TPU: corner pieces plus tongues, trimmed to the original body
module tpu_part() {
  intersection() {
    body();
    union() {
      corner_zones();
      tongues(0);
    }
  }
}

// PLA: everything else in the body, with tongue pockets, plus clips
module pla_part() {
  union() {
    difference() {
      body();
      corner_zones();
      tongues(dt_gap);
    }
    clips();
    side_pads();
  }
}

// One material: whole body, clips and pads, no split or joints
module single_part() {
  union() {
    body();
    clips();
    side_pads();
  }
}

if (part == "single") single_part();
else if (part == "tpu") tpu_part();
else if (part == "pla") pla_part();
else {
  color("DimGray") pla_part();
  color("OrangeRed") tpu_part();
}
