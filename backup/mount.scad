e = 0.1;
e2 = e * 2;
$fn = 90;

module display() {
  import("display.stl");
}

// Min X = -11.200000, Max X =  40.799999
// Min Y = -25.746000, Max Y =  26.254000
// Min Z = -0.325000, Max Z =  4.325000
round_mount_diameter = 52;
round_mount_radius = round_mount_diameter / 2;
round_mount_height = 0.325 + 4.325;

module round_mount() {
  // Translate to center based on STL min/max
  translate([11.2 - round_mount_radius, 25.746 - round_mount_radius, 0.325]) {
    import("round_mount.stl");
  }
}

difference() {
  round_mount();
  #translate([0, 0, -e]) {
    difference() {
      cylinder(d = round_mount_diameter + e2, h = round_mount_height + e2);
      translate([0, 0, -e]) {
        cylinder(r = round_mount_radius - 2, h = round_mount_height + (e * 40));
      }
    }
  }
}
