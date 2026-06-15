// Our own desired values

lcd_margin      = 6.0;  // how far out from LCD is the bevel?
shell_thickness = 1.5;  // outer shell thickness of cover
slop            = 0.3;  // apply this much Minkowski summed cube


// Measured values (or values provided by Waveshare technical drawing)

pcb_diameter   = 37.4;   // horizontal diameter of PCB circle
pcb_height2    = 40.85;  // total PCB height (longest dimension with both tabs)
pcb_height     = 40.40;  // claimed total PCB height (skips zig-zag top tab)
pcb_tab_width  = 14.6;   // width of the bottom-most tab on the PCB
pcb_tab2_width =  7.1;   // width of the zig-zag top tab on the PCB
pcb_thickness  =  1.65;  // thickness of just the PCB board itself

pcb_post_diameter =  3.5;  // outer diameter of screw post holes
pcb_post_hdist    = 30;    // outer horizontal distance between posts
pcb_post_vdist    = 22;    // outer vertical distance between posts
pcb_jst_length    = 20;    // JST header horizontal size
pcb_jst_width     =  7.8;  // JST header vertical size (total)
pcb_jst_top_width =  6;    // JST header vertical size (just the top)
jst_male_width    = 18.8;  // width of the male JST plug (approx)

lcd_diameter  = 35.7;  // horizontal diameter of LCD circle
lcd_height    = 38.6;  // total LCD height (longest dimension with tab)
lcd_tab_width = 13.3;  // width of the bottom-most tab on the LCD

total_pcb_thickness    = 3.85;  // between screen face and PCB back
total_comp_thickness   = 5.2;   // between screen face and highest component
total_jst_thickness    = 9.45;  // between screen face and JST header top
total_jst_shoulder_thickness = 6.85;  // to "shoulder" of JST header (approx)
total_jst_male_height  = 8.4;   // between screen face and JST male plug top
total_post_thickness   = 6.85;  // between screen face and post top

// Various derived values
outer_diameter   = pcb_diameter + ((lcd_margin - shell_thickness) * 2);
outer_radius     = outer_diameter / 2;
inner_diameter   = outer_diameter - (shell_thickness * 2);
inner_radius     = inner_diameter / 2;
pcb_radius       = pcb_diameter / 2;
jst_height       = total_jst_thickness - total_pcb_thickness;
jst_height2      = total_jst_shoulder_thickness - total_pcb_thickness;
post_radius      = pcb_post_diameter / 2;
post_height      = total_post_thickness - total_pcb_thickness;
lcd_radius       = lcd_diameter / 2;
lcd_thickness    = total_pcb_thickness - pcb_thickness;
pcb_outer_height = total_jst_male_height - lcd_thickness + shell_thickness;
comp_height      = total_comp_thickness - total_pcb_thickness;
jst_male_height  = total_jst_male_height - total_pcb_thickness;


// OpenSCAD temporary rendering parameters
e = 0.1;
e2 = e * 2;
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
    cube([jst_male_width, 20, pcb_thickness + jst_male_height + e]);
  }
}

//translate([0, 0, total_pcb_thickness + jst_height + e]) lcd_model();

//lcd_cutout();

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
