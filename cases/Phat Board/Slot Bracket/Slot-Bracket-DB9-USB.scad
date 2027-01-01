// Slot bracket for USB-2-232 Phat (LimeProgramming/USB-serial-mouse-adapter, KiCad/Phat)
// DB9 (rs232_1, already soldered) through the bracket, USB-A panel socket (extension to J3) below.
// Board is held by the DB9 jack screws and two grooved guide rails.
// Derived from ISA_Bracket_Eth.scad (skiselev/isa8_eth, CERN-OHL-S v2)
// Copyright (C) Sergey Kiselev <skiselev@gmail.com>
// Losely based on work by Arne Schmitz <arne.schmitz@me.com>
//
// Positions from USB-2-232.kicad_pcb (board x 122.03..201.73, y 75.69..110.74):
//   DB9 flange front face x=120.63 (1.40 in front of board edge), jack screws y=80.66/105.66 (25.0), centre y=93.16
//   board width 35.05 around DB9 centre: -17.47 / +17.58
//   no lip on Pico side from x=149.0 (U2 courtyard reaches 0.17 mm to board edge)
// Assumptions: DB9 axis 6.25 above component side (flange 12.55 sits on the board),
//   USB panel socket like the original internal case: opening 17.0 x 8.25, screws 29.5 apart (slotted 28.5..31.0)
br_width = 18.4;
br_height = 120.02;
br_thick = 1.2;
tolerance = 0.1;

br_height_wo_tongue = 112.78;
tongue_height = (br_height - br_height_wo_tongue);
tongue_width = 10.2;
tongue_cut_width = (br_width-tongue_width)/2;

tab_width=18.8;
tab_length=11.4;

cut_left_height=6;
cut_left_width=2.8;

append_right_height=2.5;
append_right_width=cut_left_width+tab_width-br_width;

tab_hole_diameter = 4.4;
tab_hole_y = tab_length+br_thick-6.35;
tab_hole_z = cut_left_width+tab_width-3.2;

// board
pcb_bottom_z = 1.0;             // board lies on 1.0 mm ledges
pcb_thick = 1.6;
pcb_top_z = pcb_bottom_z+pcb_thick;
pcb_gap = 1.40;                 // bracket inner face to board edge
pcb_length = 79.70;
pcb_edge_top = 17.47;           // DB9 centre to board edge (LED/DIP side)
pcb_edge_bottom = 17.58;        // DB9 centre to board edge (Pico side)

// DB9
db9_x = 30.0;                   // centre from bracket top
db9_axis = 6.25;                // above component side (assumption)
db9_z = pcb_top_z+db9_axis;
db9_screw = 25.0;
db9_screw_d = 3.3;              // 4-40 UNC jack screws
db9_cut_w = 17.6;               // shell 16.33 + clearance
db9_cut_h = 9.4;                // shell 7.9 + clearance

// USB-A panel socket
usb_x = 66.0;
usb_z = br_width/2;
usb_cut_w = 17.2;
usb_cut_h = 8.5;
usb_screw_min = 28.5;
usb_screw_max = 31.0;
usb_screw_d = 3.4;

// guide rails
rail_len = pcb_gap+pcb_length+0.5;
rail_wall = 2.4;
rail_clear = 0.3;               // board edge to wall
ledge = 0.8;                    // support under board
lip = 0.6;                      // overlap over board
lip_gap = 0.3;                  // above component side
lip_thick = 1.2;
rail_h = pcb_top_z+lip_gap+lip_thick;
lip_bottom_len = (149.0-0.6)-120.63;   // Pico side: lip stops before U2

// Bracket orientation: laying down on its PCB-side edge (print orientation, no supports)
// Origin - top inside corner, interior = -Y, component side = +Z

union() {
    difference() {
        blank_bracket();
        db9_cutout();
        usb_cutout();
    }
    rail(db9_x-pcb_edge_top, -1, rail_len);
    rail(db9_x+pcb_edge_bottom, 1, lip_bottom_len);
    // bottom reinforcement
    translate([cut_left_height+cut_left_width,0,0]) {
        rotate([0,0,270]) {
            rounded_cube2(3.5,100-cut_left_height-cut_left_width,1,1);
        }
    }
    // top reinforcement
    translate([cut_left_height+cut_left_width,-1,br_width-1]) {
        cube ([100-cut_left_height-cut_left_width,1,1]);
        translate([0,1,-1]) {
            rotate([45,0,0]) {
                cube([100-cut_left_height-cut_left_width,sqrt(2),sqrt(2)]);
            }
        }
    }
}

// guide rail along a board edge; s=-1 board below the edge (towards +X), s=1 board above
module rail(e, s, lip_len) {
    wall_in = e+s*rail_clear;
    // wall
    translate([s<0 ? wall_in-rail_wall : wall_in, -rail_len, 0])
        cube([rail_wall, rail_len, rail_h]);
    // ledge under the board
    translate([s<0 ? wall_in : e-ledge, -rail_len, 0])
        cube([rail_clear+ledge, rail_len, pcb_bottom_z]);
    // lip over the board
    translate([s<0 ? wall_in : e-lip, -lip_len, pcb_top_z+lip_gap])
        cube([rail_clear+lip, lip_len, lip_thick]);
    // gusset at the bracket
    hull() {
        translate([s<0 ? wall_in-rail_wall-3 : wall_in, -0.01, 0]) cube([rail_wall+3, 0.01, rail_h]);
        translate([s<0 ? wall_in-rail_wall : wall_in, -12, 0]) cube([rail_wall, 0.01, rail_h]);
    }
}

// DB9 shell opening + jack screw holes
module db9_cutout() {
    translate([db9_x,-tolerance,db9_z]) rotate([-90,0,0]) {
        linear_extrude(br_thick+tolerance*2)
            offset(r=1) square([db9_cut_w-2,db9_cut_h-2],center=true);
        for (d=[-1,1]) translate([d*db9_screw/2,0,0])
            cylinder(d=db9_screw_d,h=br_thick+tolerance*2,$fn=48);
    }
}

// USB-A panel socket opening + slotted screw holes
module usb_cutout() {
    translate([usb_x,-tolerance,usb_z]) rotate([-90,0,0]) {
        linear_extrude(br_thick+tolerance*2)
            offset(r=0.8) square([usb_cut_w-1.6,usb_cut_h-1.6],center=true);
        for (d=[-1,1]) hull() {
            translate([d*usb_screw_min/2,0,0]) cylinder(d=usb_screw_d,h=br_thick+tolerance*2,$fn=48);
            translate([d*usb_screw_max/2,0,0]) cylinder(d=usb_screw_d,h=br_thick+tolerance*2,$fn=48);
        }
    }
}

module blank_bracket() {
    translate([0,0,0]) {
        difference() {
            union() {
                // the main bracket sheet
                cube([br_height_wo_tongue,br_thick,br_width]);
                // appendix - top right
                translate([0,0,br_width]) {
                    cube([append_right_height,br_thick,append_right_width]);
                }
                translate([append_right_height-append_right_width,0,br_width]) {
                    rotate([0,45,0]) {
                        cube([append_right_width*sqrt(2),br_thick,append_right_width*sqrt(2)]);
                    }
                }
                // mounting tab
                translate([-br_thick,0,cut_left_width]) {
                    //cube([br_thick,tab_length+br_thick,tab_width]);
                    rotate([90,0,90]) {
                        rounded_cube2(tab_length+br_thick,tab_width,br_thick,2);
                    }
                    translate([0,br_thick+tab_length-6.35,cut_left_width+tab_width]) {
                    }
                }
            }
            // cut corner towards the tongue (closer to PCB)
            translate([br_height_wo_tongue-tongue_cut_width,-tolerance,0]){
                rotate([0,45,0]) {
                    cube([tongue_cut_width*sqrt(2),br_thick+tolerance*2,tongue_cut_width*sqrt(2)]);
                }
            }
            // cut corner towards the tongue (farther from PCB)
            translate([br_height_wo_tongue-tongue_cut_width,-tolerance,br_width]){
                rotate([0,45,0]) {
                    cube([tongue_cut_width*sqrt(2),br_thick+tolerance*2,tongue_cut_width*sqrt(2)]);
                }
            }
            // cutout - top left
            translate([-tolerance,-tolerance,-tolerance]) {
                cube([cut_left_height+tolerance,br_thick+tolerance*2,cut_left_width+tolerance]);
            }
            translate([cut_left_height-cut_left_width,-tolerance,0]) {
                rotate([0,45,0]) {
                    cube([cut_left_width*sqrt(2),br_thick+tolerance*2,cut_left_width*sqrt(2)]);
                }
            }
            // mounting tab - slot for the screw
            translate([-br_thick-tolerance,tab_hole_y,tab_hole_z]) {
                rotate([0,90,0]) {
                    cylinder(d=tab_hole_diameter,h=br_thick+tolerance*2,$fn=64);
                }
                translate([0,-tab_hole_diameter/2,0]) {
                    cube([br_thick+tolerance*2,tab_hole_diameter,3.2+tolerance]);
                }
            }
        }
    }
    // the tongue
    translate([br_height_wo_tongue-0.5,br_thick,tongue_cut_width]) { // 0.5 overlap: one solid
        //cube([tongue_height,br_thick,tongue_width]);
        rotate([90,0,0]) {
            rounded_cube2(tongue_height+0.5,tongue_width,br_thick,2);
        }
    }
}



// rounded_cube2 - draws a "cube" with two rounded corners
// it is assumed that the cube lays in the X-Y plane
// and the rounded corner is in Z axis
module rounded_cube2(x,y,z,r) {
    union() {
        cube([x-r,y,z]);
        hull() {
            translate([x-r,r,0]) {
                cylinder(r=r,h=z,$fn=64);
            }
            translate([x-r,y-r,0]) {
                cylinder(r=r,h=z,$fn=64);
            }
        }
    }
}