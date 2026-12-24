/*
  DNA base-pair model — angular keyed joints, magnet recesses, and letter inlays.
  Units: millimetres.

  IMPORTANT DESIGN NOTES
  - C is the female/socket part; G is its matching male/tongue part.
  - A is a differently keyed female/socket part; T is its matching male/tongue part.
  - CG remains an angular trapezoidal key; AT uses a fully rounded, capsule-ended key.
  - The CG and AT keys are geometrically different and are not interchangeable.
  - CG has two blind magnet recesses per part, one in each sloping face; the wider key leaves a solid back wall.
  - AT has one blind magnet recess per part, centred on a flattened land at the rounded end.
  - Body dimensions are based on the user's reference example, adjusted to leave wall thickness around the magnets.

  Select the model with `part` below:
    "assembly"  — full double-helix frame with alternating base pairs
    "dna_frame" — complete frame preview
    "rail_left", "rail_right", "frame_mounts", "frame_end_bridges" — frame STL components
    "pair_demo" — C-G and A-T pairs next to each other
    "C", "G", "A", "T" — single base body
    "letter_C", "letter_G", "letter_A", "letter_T" — separate letter inserts
    "print_plate" — all four bodies and all four letter inserts arranged for preview

  For printing the frame, export its four components separately. The complete `dna_frame`
  selector is intended for visual assembly preview; separate component STL files render faster.

  Set russian_letters = true for Ц/Г/А/Т or false for C/G/A/T.
*/

// -------------------- User settings --------------------
part = "pair_demo";
russian_letters = false;
show_magnet_pockets = true;
show_letter_inlays = true;

// -------------------- Main body dimensions --------------------
body_w = 26.0;       // cross-section width of each block
body_h = 21.0;       // block length; pair span = 2*body_h = 42 mm
body_t = 9.0;        // thickness

// -------------------- Keyed joint profiles: angular CG and rounded AT --------------------
// CG: centred trapezoidal socket/tongue.
cg_center_x = body_w/2;
cg_mouth_w  = 12.0;
cg_tip_w    = 9.5;
cg_depth    = 9.0;

// AT: rounded capsule-ended key, offset from CG so the pairs cannot be interchanged.
at_center_x = body_w/2; // centred circular A-T connector
at_round_d  = 8.0;
at_depth    = 10.0;
at_round_r  = at_round_d/2;

fit_clearance = 0.25;   // clearance around mating polygon for FDM printing
edge_epsilon  = 0.15;

// -------------------- Cylindrical magnet recesses --------------------
magnet_diameter = 4.8;
magnet_length   = 4.5;
magnet_clearance = 0.25;
magnet_hole_diameter = magnet_diameter + magnet_clearance; // 5.05 mm
magnet_hole_depth    = magnet_length + 0.30;               // 4.80 mm
magnet_q = 0.30; // position halfway along each sloping side

// -------------------- Letter pockets and inserts --------------------
letter_font = "Arial:style=Bold";
letter_size = 8.25;
letter_pocket_depth = 1.50;
letter_pocket_clearance = 0.15;
letter_insert_height = 1.25;
letter_y_offset = 5.25;  // position away from the mating feature

// -------------------- DNA frame --------------------
pair_span = 2*body_h;
helix_radius = pair_span/2;
helix_height = 112;
helix_turns = 1.0;
pair_count = 8;
rail_diameter = 4.2;
mount_depth = 3.2;
mount_wall = 1.0;
mount_clearance = 0.30;

$fn = 96;

// -------------------- Profile helpers --------------------
function is_at(kind) = (kind == "AT");
function joint_center(kind) = is_at(kind) ? at_center_x : cg_center_x;
function joint_mouth(kind)  = cg_mouth_w;
function joint_tip(kind)    = cg_tip_w;
function joint_depth(kind)  = cg_depth;
function joint_delta(kind) = (joint_mouth(kind)-joint_tip(kind))/2;
function joint_edge_len(kind) = sqrt(joint_depth(kind)*joint_depth(kind) + joint_delta(kind)*joint_delta(kind));
function base_color(code) =
    code == "C" ? [0.18,0.55,0.82] :
    code == "G" ? [0.25,0.68,0.32] :
    code == "A" ? [0.92,0.53,0.16] : [0.90,0.78,0.20];
function glyph(code) = russian_letters ?
    (code == "C" ? "Ц" : code == "G" ? "Г" : code == "A" ? "А" : "Т") : code;

// -------------------- 2D connector profiles --------------------
// CG: angular trapezoid socket/tongue.
// AT: rounded U-shaped socket and matching round-ended tongue.
module female_outline_2d(kind="CG") {
    c = joint_center(kind);
    if (is_at(kind)) {
        r = at_round_r + fit_clearance;
        cy = body_h - at_depth + at_round_r;
        flat_y = cy-r*0.70;
        difference() {
            square([body_w, body_h]);
            union() {
                intersection() {
                    translate([c, cy]) circle(r=r);
                    translate([c-r-edge_epsilon, flat_y])
                        square([2*r+2*edge_epsilon, r+edge_epsilon]);
                }
                translate([c-r, cy]) square([2*r, body_h-cy+edge_epsilon]);
            }
        }
    } else {
        mouth = cg_mouth_w + 2*fit_clearance;
        tip = cg_tip_w + 2*fit_clearance;
        depth = cg_depth + fit_clearance;
        difference() {
            square([body_w, body_h]);
            polygon(points=[
                [c-mouth/2, body_h+edge_epsilon],
                [c-tip/2,   body_h-depth],
                [c+tip/2,   body_h-depth],
                [c+mouth/2, body_h+edge_epsilon]
            ]);
        }
    }
}

module male_outline_2d(kind="CG") {
    c = joint_center(kind);
    if (is_at(kind)) {
        r = at_round_r;
        cy = -at_depth + r;
        flat_y = cy-r*0.70;
        union() {
            square([body_w, body_h]);
            translate([c-r, -at_depth+r]) square([2*r, at_depth-r]);
            intersection() {
                translate([c, cy]) circle(r=r);
                translate([c-r-edge_epsilon, flat_y])
                    square([2*r+2*edge_epsilon, r+edge_epsilon]);
            }
        }
    } else {
        union() {
            square([body_w, body_h]);
            polygon(points=[
                [c-cg_mouth_w/2, edge_epsilon],
                [c-cg_tip_w/2,   -cg_depth],
                [c+cg_tip_w/2,   -cg_depth],
                [c+cg_mouth_w/2, edge_epsilon]
            ]);
        }
    }
}

// -------------------- Cylindrical magnet holes --------------------
// Creates a cylinder with its axis along a 2D direction in the XY plane.
module cylinder_on_xy(start_point, direction, depth, diameter) {
    axis = [-direction[1], direction[0], 0];
    translate(start_point)
        rotate(a=90, v=axis)
            cylinder(h=depth, d=diameter, center=false);
}

// A magnet sits on each angled flank: two blind pockets per base part.
// Female holes drill outward from the socket wall into the surrounding block.
// Male holes drill inward from the exposed tongue flanks into the tongue.
module magnet_pockets(kind="CG", male=false) {
    if (is_at(kind)) {
        // One magnet in the rounded end of A and one matching magnet in the T socket.
        // Both pockets are blind: the cutter starts just outside the mating surface
        // and stops inside the body, leaving a solid back wall.
        c = at_center_x;
        // The rounded end has a short flat land so the circular magnet bore
        // is not clipped by the two curved side surfaces.
        flat_y_male = -at_depth + at_round_r - at_round_r*0.70;
        flat_y_female = body_h - at_depth + at_round_r - at_round_r*0.70;
        if (male) {
            translate([c, flat_y_male-0.02, body_t/2])
                rotate([-90,0,0])
                    cylinder(h=magnet_hole_depth, d=magnet_hole_diameter);
        } else {
            translate([c, flat_y_female+0.02, body_t/2])
                rotate([90,0,0])
                    cylinder(h=magnet_hole_depth, d=magnet_hole_diameter);
        }
    } else {
        c = joint_center(kind);
        mouth = cg_mouth_w;
        depth = cg_depth;
        delta = joint_delta(kind);
        edge_len = joint_edge_len(kind);
        female_mouth = mouth + 2*fit_clearance;
        female_depth = depth + fit_clearance;
        female_edge_len = sqrt(female_depth*female_depth + delta*delta);

        for (side=[-1,1]) {
            if (male) {
                px = c + side*(mouth/2 - magnet_q*delta);
                py = -magnet_q*depth;
                nx = side*depth/edge_len;
                ny = -delta/edge_len;
                // Blind bore; depth is limited to the specified magnet length + clearance.
                start = [px + nx*0.08, py + ny*0.08, body_t/2];
                cylinder_on_xy(start, [-nx,-ny,0], magnet_hole_depth, magnet_hole_diameter);
            } else {
                px = c + side*(female_mouth/2 - magnet_q*delta);
                py = body_h - magnet_q*female_depth;
                nx = side*female_depth/female_edge_len;
                ny = -delta/female_edge_len;
                start = [px - nx*0.10, py - ny*0.10, body_t/2];
                // Shorter cutter than the previous version, leaving a solid rear wall.
                cylinder_on_xy(start, [nx,ny,0], magnet_hole_depth, magnet_hole_diameter);
            }
        }
    }
}

// -------------------- Letter engraving and inlays --------------------
function letter_center_y(male=false) = male ? body_h-letter_y_offset : letter_y_offset;

module letter_shape_2d(code, pocket=false) {
    if (pocket)
        offset(delta=letter_pocket_clearance)
            text(glyph(code), size=letter_size, font=letter_font,
                 halign="center", valign="center");
    else
        text(glyph(code), size=letter_size, font=letter_font,
             halign="center", valign="center");
}

module letter_recess(code, male=false) {
    translate([body_w/2, letter_center_y(male), body_t-letter_pocket_depth])
        linear_extrude(height=letter_pocket_depth+0.20)
            letter_shape_2d(code, true);
}

module base_body(code="C", male=false, kind="CG") {
    difference() {
        linear_extrude(height=body_t)
            if (male) male_outline_2d(kind);
            else female_outline_2d(kind);

        letter_recess(code, male);
        if (show_magnet_pockets)
            magnet_pockets(kind, male);
    }
}

module letter_insert(code="C") {
    linear_extrude(height=letter_insert_height)
        letter_shape_2d(code, false);
}

module placed_letter(code="C", male=false) {
    translate([body_w/2, letter_center_y(male), body_t-letter_pocket_depth+0.04])
        letter_insert(code);
}

module colored_base(code="C", male=false, kind="CG", col=[0.6,0.7,0.8]) {
    color(col) base_body(code, male, kind);
    if (show_letter_inlays)
        color([0.94,0.94,0.90]) placed_letter(code, male);
}

// -------------------- Pair geometry --------------------
// In local coordinates the female block is below the joint, male block above it.
// Rotate -90 degrees so the assembled pair spans from left strand to right strand.
module pair_axis(left_code="C", right_code="G", kind="CG", add_letters=true) {
    rotate([0,0,-90])
        translate([-body_w/2,0,0]) {
            color(base_color(left_code)) base_body(left_code, false, kind);
            translate([0,body_h,0])
                color(base_color(right_code)) base_body(right_code, true, kind);
            if (add_letters) {
                color([0.96,0.96,0.92]) placed_letter(left_code, false);
                translate([0,body_h,0])
                    color([0.96,0.96,0.92]) placed_letter(right_code, true);
            }
        }
}

module pair_cg() {
    pair_axis("C","G","CG", show_letter_inlays);
}
module pair_at() {
    pair_axis("A","T","AT", show_letter_inlays);
}

module pair_demo() {
    // Two pairs separated for clear inspection of the different angular keys.
    translate([-13, 12, 0]) pair_cg();
    translate([-13,-34, 0]) pair_at();
}

// -------------------- Helix frame --------------------
function helix_angle(z) = 360*helix_turns*z/helix_height;
function rail_point(z, side=1) = [
    side*helix_radius*cos(helix_angle(z)),
    side*helix_radius*sin(helix_angle(z)),
    z
];
function row_z(i) = 8 + i*(helix_height-16)/(pair_count-1);
function pair_angle(z) = helix_angle(z) + 180;

module strand(side=1, segments=48) {
    // Continuous twisted rail. The positive twist matches helix_angle() and rail_point().
    rotate([0,0,(side==1)?0:180])
        linear_extrude(height=helix_height,
                       twist=360*helix_turns,
                       slices=segments,
                       convexity=10)
            translate([helix_radius,0,0]) circle(d=rail_diameter);
}

// Socket at the first (left) end; the rectangular base end slides in along +X.
module left_end_socket() {
    // Open sleeve assembled from simple bars (no boolean cavity operation).
    // The block end enters from +X and stops against the back wall.
    union() {
        translate([-mount_wall/2,0,body_t/2])
            cube([mount_wall, body_w+2*mount_wall, body_t+2*mount_wall], center=true);
        translate([mount_depth/2,0,body_t+mount_wall/2])
            cube([mount_depth, body_w+2*mount_wall, mount_wall], center=true);
        translate([mount_depth/2,0,-mount_wall/2])
            cube([mount_depth, body_w+2*mount_wall, mount_wall], center=true);
        for (side=[-1,1])
            translate([mount_depth/2,side*(body_w/2+mount_wall/2),body_t/2])
                cube([mount_depth,mount_wall,body_t], center=true);
    }
}

// Matching sleeve at the second end; it opens toward -X.
module right_end_socket() {
    union() {
        translate([mount_wall/2,0,body_t/2])
            cube([mount_wall, body_w+2*mount_wall, body_t+2*mount_wall], center=true);
        translate([-mount_depth/2,0,body_t+mount_wall/2])
            cube([mount_depth, body_w+2*mount_wall, mount_wall], center=true);
        translate([-mount_depth/2,0,-mount_wall/2])
            cube([mount_depth, body_w+2*mount_wall, mount_wall], center=true);
        for (side=[-1,1])
            translate([-mount_depth/2,side*(body_w/2+mount_wall/2),body_t/2])
                cube([mount_depth,mount_wall,body_t], center=true);
    }
}

module frame_mounts() {
    for (i=[0:pair_count-1]) {
        z = row_z(i);
        a = pair_angle(z);
        pL = rail_point(z,1);
        pR = rail_point(z,-1);
        translate([pL[0],pL[1],z-body_t/2]) rotate([0,0,a]) left_end_socket();
        translate([pR[0],pR[1],z-body_t/2]) rotate([0,0,a]) right_end_socket();
    }
}

module frame_end_bridges() {
    for (z_end=[0,helix_height]) {
        p1 = rail_point(z_end,1);
        p2 = rail_point(z_end,-1);
        hull() {
            translate(p1) sphere(d=rail_diameter,$fn=24);
            translate(p2) sphere(d=rail_diameter,$fn=24);
        }
    }
}

module dna_frame() {
    // Full preview assembly. For STL export, select rail_left, rail_right,
    // frame_mounts, and frame_end_bridges separately; this avoids a slow global CGAL union.
    strand(1,48);
    strand(-1,48);
    frame_end_bridges();
    frame_mounts();
}

module placed_pair(i, left_code="C", right_code="G", kind="CG") {
    z = row_z(i);
    a = pair_angle(z);
    pL = rail_point(z,1);
    translate([pL[0],pL[1],z-body_t/2])
        rotate([0,0,a]) pair_axis(left_code,right_code,kind,true);
}

module assembly() {
    color([0.54,0.62,0.70]) dna_frame();
    for (i=[0:pair_count-1]) {
        if (i%2==0) placed_pair(i,"C","G","CG");
        else placed_pair(i,"A","T","AT");
    }
}

// -------------------- Print layout preview --------------------
module print_plate() {
    gap = 4;
    translate([0,0,0]) colored_base("C",false,"CG",[0.18,0.55,0.82]);
    translate([body_w+gap,0,0]) colored_base("G",true,"CG",[0.25,0.68,0.32]);
    translate([0,body_h+gap,0]) colored_base("A",false,"AT",[0.92,0.53,0.16]);
    translate([body_w+gap,body_h+gap,0]) colored_base("T",true,"AT",[0.90,0.78,0.20]);
    // Four separate inlays are placed beside the blocks for preview.
    translate([2*body_w+2*gap,0,0]) letter_insert("C");
    translate([2*body_w+2*gap+10,0,0]) letter_insert("G");
    translate([2*body_w+2*gap,12,0]) letter_insert("A");
    translate([2*body_w+2*gap+10,12,0]) letter_insert("T");
}

// -------------------- Output selection --------------------
if (part == "assembly") {
    assembly();
} else if (part == "rail_left") {
    strand(1,48);
} else if (part == "rail_right") {
    strand(-1,48);
} else if (part == "frame_mounts") {
    frame_mounts();
} else if (part == "frame_end_bridges") {
    frame_end_bridges();
} else if (part == "dna_frame") {
    dna_frame();
} else if (part == "pair_demo") {
    pair_demo();
} else if (part == "pair_CG") {
    pair_cg();
} else if (part == "pair_AT") {
    pair_at();
} else if (part == "print_plate") {
    print_plate();
} else if (part == "C") {
    color([0.18,0.55,0.82]) base_body("C",false,"CG");
} else if (part == "G") {
    color([0.25,0.68,0.32]) base_body("G",true,"CG");
} else if (part == "A") {
    color([0.92,0.53,0.16]) base_body("A",false,"AT");
} else if (part == "T") {
    color([0.90,0.78,0.20]) base_body("T",true,"AT");
} else if (part == "letter_C") {
    letter_insert("C");
} else if (part == "letter_G") {
    letter_insert("G");
} else if (part == "letter_A") {
    letter_insert("A");
} else if (part == "letter_T") {
    letter_insert("T");
} else {
    echo("Unknown part. Use assembly, dna_frame, pair_demo, pair_CG, pair_AT, print_plate, C/G/A/T, or letter_C/G/A/T.");
}
