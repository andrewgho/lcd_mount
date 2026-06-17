// Waveshare 1.28" Round LCD Display Module - Parametric Model
// Refined from reference_model.stl and official technical drawings

// --- Parametric Variables ---
// All dimensions in mm

// Main PCB
board_radius = 18.75;
board_thickness = 1.6;

// USB Tab (Large bump-out)
usb_tab_x = 21.7;
usb_tab_y = 6.93 * 2;
// Transition points for the two-segment join
usb_trans_x = 11.945;
usb_trans_y = 14.453;
usb_start_x = 9.717;
usb_start_y = 16.036;

// Small Tab (Opposite side)
small_tab_x = -18.7;
small_tab_width = 14.0;

// Mounting Posts (Screw Posts)
// Pattern is +/- 9.3mm (X) and +/- 13.3mm (Y)
post_spacing_x = 9.33 * 2;
post_spacing_y = 13.32 * 2;
post_diameter = 3.5; // Larger as requested
post_height = 3.1; // Height from back of PCB

// JST Header (PH2.0 8-Pin)
header_width = 6.0;
header_height = 20.0;
header_depth = 4.5;
header_x_offset = -6.5; // Flush with screw posts (outer edge at -9.5)
header_y_offset = 0;

// Display Glass
display_diameter = 32.4;
display_thickness = 2.0;

// Rendering options
$fn = 90;

// --- Modules ---

module board_profile() {
    linear_extrude(height=board_thickness, center=true)
    union() {
        // Main circular body (clipped by small tab)
        intersection() {
            circle(r=board_radius);
            translate([small_tab_x + 50, 0]) square([100, 100], center=true);
        }
        
        // USB Tab with two-segment transition
        polygon(points=[
            [usb_start_x, usb_start_y],
            [usb_trans_x, usb_trans_y],
            [usb_tab_x, usb_tab_y/2],
            [usb_tab_x, -usb_tab_y/2],
            [usb_trans_x, -usb_trans_y],
            [usb_start_x, -usb_start_y],
            [0, 0]
        ]);
        
        // Small Tab (roughly flat edge at -18.7)
        translate([small_tab_x + 0.5, 0])
        square([1.0, small_tab_width], center=true);
    }
}

module display_glass() {
    color("black", 0.8)
    translate([0, 0, board_thickness/2])
    cylinder(d=display_diameter, h=display_thickness);
}

module mounting_posts() {
    color("gray")
    for(x = [-1, 1], y = [-1, 1]) {
        translate([x * post_spacing_x/2, y * post_spacing_y/2, -board_thickness/2 - post_height])
        cylinder(d=post_diameter, h=post_height);
    }
}

module jst_header() {
    color("white")
    // Positioned on the back of the PCB
    translate([header_x_offset - header_width/2, -header_height/2, -board_thickness/2 - header_depth])
    cube([header_width, header_height, header_depth]);
}

// Complete Assembly
module waveshare_128_round_lcd() {
    union() {
        color("forestgreen") board_profile();
        display_glass();
        mounting_posts();
        jst_header();
    }
}

module reference_model() {
  import("display.stl");
}

// Preview
waveshare_128_round_lcd();

translate([0, 0, -10]) reference_model();

translate([0, 0, -20]) {
  intersection() {
    board_profile();
    reference_model();
  }
}
