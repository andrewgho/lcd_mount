// Our own desired values
lcd_margin      = 6.5;  // how far out from LCD is the bevel?
shell_thickness = 1.5;  // outer shell thickness of cover
chamfer         = 0.6;  // outer chamfer height and depth
slop            = 0.4;  // apply this much Minkowski summed cube

// Measured values (or values provided by Waveshare technical drawing)
pcb_diameter   = 37.4;   // horizontal diameter of PCB circle
pcb_height2    = 40.85;  // total PCB height (longest dimension with both tabs)
pcb_height     = 40.40;  // claimed total PCB height (skips zig-zag top tab)
pcb_tab_width  = 14.6;   // width of the bottom-most tab on the PCB
pcb_tab2_width =  7.1;   // width of the zig-zag top tab on the PCB
pcb_thickness  =  1.65;  // thickness of just the PCB board itself

pcb_post_diameter =  3.6;  // outer diameter of screw post holes
pcb_post_hdist    = 30;    // outer horizontal distance between posts
pcb_post_vdist    = 22.2;  // outer vertical distance between posts
pcb_jst_length    = 20;    // JST header horizontal size
pcb_jst_width     =  8;    // JST header vertical size (total)
pcb_jst_top_width =  7;    // JST header vertical size (just the top)
jst_male_width    = 18.8;  // width of the male JST plug (approx)
jst_male_depth    =  3.4;  // how far out from top of header plug goes (approx)
jst_cables_width  = 16;    // width of the cables coming out from plug (approx)

lcd_diameter  = 35.7;  // horizontal diameter of LCD circle
lcd_height    = 38.6;  // total LCD height (longest dimension with tab)
lcd_tab_width = 13.3;  // width of the bottom-most tab on the LCD

total_pcb_thickness     = 3.85;  // between screen face and PCB back
total_comp_thickness    = 5.2;   // between screen face and highest component
total_jst_thickness     = 9.45;  // between screen face and JST header top
total_jst_shoulder_thickness = 8.5;  // to "shoulder" of JST header (approx)
total_jst_male_height   = 8.4;   // between screen face and JST male plug top
total_jst_cables_height = 7;     // between screen face and cables (approx)
total_post_thickness    = 6.9;   // between screen face and post top

// Various derived values
chamfer2          = chamfer * 2;
outer_diameter    = pcb_diameter + ((lcd_margin - shell_thickness) * 2);
outer_radius      = outer_diameter / 2;
inner_diameter    = outer_diameter - (shell_thickness * 2);
inner_radius      = inner_diameter / 2;
pcb_radius        = pcb_diameter / 2;
jst_height        = total_jst_thickness - total_pcb_thickness;
jst_height2       = total_jst_shoulder_thickness - total_pcb_thickness;
post_radius       = pcb_post_diameter / 2;
post_height       = total_post_thickness - total_pcb_thickness;
lcd_radius        = lcd_diameter / 2;
lcd_thickness     = total_pcb_thickness - pcb_thickness;
pcb_outer_height  = total_jst_male_height - lcd_thickness + shell_thickness;
comp_height       = total_comp_thickness - total_pcb_thickness;
jst_male_height   = total_jst_male_height - total_pcb_thickness;
jst_cables_height = total_jst_cables_height - total_pcb_thickness;

// OpenSCAD temporary rendering parameters
e = 0.1;
e2 = e * 2;
e4 = e * 4;
$fn = 90;

module base_pcb(thickness = pcb_thickness) {
  pcb_tab_y = -(pcb_radius + (pcb_height - pcb_diameter));
  pcb_tab2_y = pcb_radius + (pcb_height2 - pcb_height);
  hull() {
    // Base (assumed) circle
    cylinder(d = pcb_diameter, h = thickness);
    // The larger bottom tab where usually a USB connector would go
    translate([-pcb_tab_width / 2, pcb_tab_y]) {
      cube([pcb_tab_width, e, thickness]);
    }
    // The "fuzzy" zig-zag smaller top tab where the wire harness goes out
    translate([-pcb_tab2_width / 2, pcb_tab2_y]) {
      cube([pcb_tab2_width, e, thickness]);
    }
  }
}

// LCD is another circle with tab
module lcd() {
  lcd_tab_y = -(lcd_radius + (lcd_height - lcd_diameter));
  hull() {
    cylinder(d = lcd_diameter, h = lcd_thickness);
    translate([-lcd_tab_width / 2, lcd_tab_y - e]) {
      cube([lcd_tab_width, e, lcd_thickness]);
    }
  }
}

// Assume posts are evenly distributed around the center of the PCB circle
module posts(height = post_height) {
  x_offset = (pcb_post_hdist / 2) - post_radius;
  y_offset = (pcb_post_vdist / 2) - post_radius;
  module post() {
    cylinder(d = pcb_post_diameter, h = height);
  }
  translate([-x_offset, -y_offset]) post();
  translate([-x_offset,  y_offset]) post();
  translate([ x_offset, -y_offset]) post();
  translate([ x_offset,  y_offset]) post();
}

// JST header appears horizontally centered, vertically top aligned with posts
// Position: centered horizontally, flush with x-y and y-z planes
module jst_header() {
  mirror([0, 0, 1]) {
    translate([-pcb_jst_length / 2, -pcb_jst_width]) {
      hull() {
        cube([pcb_jst_length, pcb_jst_width, jst_height2]);
        translate([0, pcb_jst_width - pcb_jst_top_width]) {
          cube([pcb_jst_length, pcb_jst_top_width, jst_height]);
        }
      }
    }
  }
}

// Display model with colors for human consideration
module lcd_model() {
  color("DarkGreen") base_pcb();
  color("Black") translate([0, 0, pcb_thickness]) lcd();
  color("DarkGoldenrod") translate([0, 0, -post_height]) posts();
  color("Beige") translate([0, pcb_post_vdist / 2]) jst_header();
}

// Just a model to cut out
module lcd_cutout() {
  base_pcb(total_pcb_thickness + e);
  translate([0, 0, -post_height]) posts();
  // Cutout to allow space for SMD componentry
  translate([0, 0, -comp_height]) hull() posts(comp_height + e);
  translate([0, pcb_post_vdist / 2]) jst_header();
  translate([0, (pcb_post_vdist / 2 + e)]) jst_header();
  // Cutout to allow space for JST male plug and cables
  translate([-jst_male_width / 2, pcb_post_vdist / 2, -jst_male_height]) {
    // Male plug portion
    cube([jst_male_width, jst_male_depth + slop, pcb_thickness + jst_male_height + e]);
  }
  translate([-jst_male_width / 2, pcb_post_vdist / 2, -jst_cables_height]) {
    // Clear a raceway at the height of the cables
    cube([jst_male_width, 20, pcb_thickness + jst_cables_height + e]);
  }
}

// More empirically measured values post working mount_bottom() print
bottom_mount_height = 7.75;
bottom_mount_od = 47.2;
bottom_to_lcd_surface = 10.1;
bottom_to_cables = 6;
lcd_visible_diameter = 32;

// Derived values for top cover
cover_id = bottom_mount_od + slop;
cover_od = cover_id + (2 * shell_thickness);
internal_height = bottom_to_lcd_surface + slop;
cover_height = internal_height + shell_thickness;

module mount_bottom() {
  difference() {
    translate([0, 0, pcb_thickness - pcb_outer_height]) {
      cylinder(d = outer_diameter, h = pcb_outer_height);
    }
    minkowski() {
      lcd_cutout();
      cube([slop, slop, slop]);
    }
    translate([0, 0, e]) base_pcb(total_pcb_thickness);
  }
  // Extend out to index to top cover's cable slot
  translate([0, 0, pcb_thickness - pcb_outer_height]) {
    lip_width = jst_cables_width - e2;
    intersection() {
      cylinder(d = cover_od, h = shell_thickness);
      translate([-lip_width / 2, (cover_od / 2) - (shell_thickness * 2)]) {
        cube([lip_width, shell_thickness * 2, shell_thickness]);
      }
    }
  }
}

module mount_top() {
  difference() {
    cylinder(d = cover_od, h = cover_height);
    // Shell interior
    translate([0, 0, -e]) {
      cylinder(d = cover_id, h = internal_height + e);
    }
    // Cut away through-hole for actual display
    cylinder(d = lcd_visible_diameter, h = cover_height + e);
    // Cut away inner bezel chamfer
    translate([0, 0, internal_height - e]) {
      // This interior cutout is just a tapered cylinder
      cylinder(d1 = lcd_visible_diameter - e2,
               d2 = lcd_visible_diameter + shell_thickness + e2,
               h = shell_thickness + e2);
    }
    // Cut away outer bezel chamfer
    translate([0, 0, cover_height - chamfer - e]) {
      // Cutout is a ring with another angled ring cut out of it
      difference() {
        cylinder(d = cover_od + e2, h = chamfer + e2);
        translate([0, 0, -e]) {
          cylinder(d = cover_od - chamfer2, h = chamfer + e4);
          cylinder(d1 = cover_od + e4, d2 = cover_od - chamfer2 - e4, h = chamfer + e4);
        }
      }
    }
    // Cut away cable raceway
    translate([-jst_cables_width / 2, 0, -e]) {
      cube([jst_cables_width, (cover_od / 2) + e, bottom_to_cables]);
    }
  }
}

module exploded_view() {
  mount_bottom();
  translate([0, 0, 10]) lcd_model();
  translate([0, 0, 20]) mount_top();
}

module printable_view() {
  translate([(cover_od / 2) + 2, 0, cover_height]) mirror([0, 0, 1]) mount_top();
  translate([-(outer_diameter / 2) - 2, 0, pcb_outer_height - pcb_thickness]) mount_bottom();
}

//exploded_view();
printable_view();
