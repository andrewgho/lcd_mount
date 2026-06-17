// Waveshare 1.28" Round LCD Display Module - Parametric Model
// Reverse engineered from display.stl and Waveshare documentation (RP2040-LCD-1.28 style)

// --- Parametric Variables ---
// All dimensions in mm

// Base Circular Profile
board_radius = 18.25; // Main PCB radius (36.5mm diameter)
board_thickness = 1.6;

// Bump-outs (Ears/Tabs)
// The profile is circular with two smooth protrusions on the X-axis
usb_tab_extension = 21.7 - board_radius;  // ~3.45mm extension
small_tab_extension = 18.7 - board_radius; // ~0.45mm extension
tab_width = 14.0; // Width of the tabs in Y

// Display Glass
display_diameter = 32.4;
display_thickness = 2.0;
display_z_offset = -1.15; // Top surface relative to PCB top (STL coordinate system)

// Mounting Posts (Found via STL analysis)
// Pattern is roughly 18.6mm x 26.6mm
post_spacing_x = 18.6;
post_spacing_y = 26.6;
post_diameter = 2.5; 
post_height = 1.6 + 1.2; // Extends from back of PCB

// JST style Header (PH2.0 8-Pin)
header_width = 6.0;
header_height = 20.0;
header_depth = 4.5;
header_x_offset = -4.75; 
header_y_offset = 0;

// Rendering options
$fn = 60;

// --- Modules ---

module board_profile() {
    hull() {
        // Main circle
        cylinder(r=board_radius, h=board_thickness, center=true);
        
        // USB Tab (Large)
        translate([board_radius + usb_tab_extension - 2, 0, 0])
        cube([4, tab_width, board_thickness], center=true);
        
        // Small Tab (Opposite side)
        translate([-(board_radius + small_tab_extension - 1), 0, 0])
        cube([2, tab_width * 0.8, board_thickness], center=true);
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

// To use for enclosure cutouts:
/*
difference() {
    your_case();
    waveshare_128_round_lcd();
    // Add extra clearance as needed
}
*/
