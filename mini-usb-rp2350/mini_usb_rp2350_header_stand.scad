// Header soldering stand for the "Mini USB RP2350" (RP2350A) board with a
// PCB USB-A plug. Designed by Nologo (No Name Technology, nologo.tech);
// also sold by Tenstar Robot and others as "RP2350-USB".
// Written by Claude at Bob's direction.
//
// Geometry from Nologo's dimension drawing on the product page
// (https://www.nologo.tech/product/raspberrypie/RP2350/rp2350usb/rp2350_usb1.html,
// "尺寸图", image assets/img/raspberrypie/USBRP2350/1.png; the page is only on Nologo's
// Chinese site, not the English one):
//   board body 25.40 x 17.78 mm, plus a 12.70 mm long, 12.19 mm wide PCB USB-A
//   plug tongue centred on the short USB end
//   2 x 9 pins, 2.54 mm pitch: the rows are 15.24 mm apart (1.27 mm in from the
//   long edges), and the end pins are 20.32 mm apart (2.54 mm in from the short edges)
//   Maker Port (4-pin JST SH, "C D V G") at the far end, overhanging the edge
//   slightly; RST and BOOT buttons beside it, about 1.4 mm from the pin rows
// No STEP model could be downloaded (Nologo's file server certificate has
// expired), so the component-side pocket clears the whole area between the rows.
//
// Coordinates: x along the board from the USB end (0..25.4), y across it
// (0..17.78). Seen from the component side with the USB plug to the left,
// header J3 (5V, GND, 3V3, GP29...) is the upper row and J4 (GP0..GP8) the lower.
//
// How it is used:
//   1. Drop generic male headers into the stand, LONG pins down, so the
//      plastic bodies sit flat on the stand's top face.
//   2. Lay the board over the short pins and solder. The USB plug hangs out
//      over the "USB" end of the stand.
//
// body_side = "bottom": header plastic under the board. Board goes component
//                       side UP. Flat top.
// body_side = "top":    header plastic on the component side. Board goes
//                       component side DOWN, and the area between the rows
//                       is pocketed to clear the parts.
// The two rows are identical in position, so flipping the board moves no holes;
// the two variants differ only in the pocket.
//
// Print top face up (holes vertical). No supports needed.

/* [Main] */
// Which side of the board the header plastic goes on
body_side      = "bottom"; // [bottom, top]
// Pin hole diameter as drawn; printed holes come out smaller (1.3 tested on a Pico 2 print)
hole_d         = 1.3; // [0.8:0.05:1.6]
// Stand thickness = hole depth (holes go through)
stand_h        = 8.0; // [4:0.5:15]
// Stand extends this far past the board outline
margin         = 4.0; // [2:0.5:10]
// Corner radius of the stand
corner_r       = 2.0; // [0:0.5:5]

/* [Hole entry] */
// Chamfer depth at the top of each hole
countersink    = 0.4; // [0:0.05:1]
// Relieves elephant's-foot shrink of the holes
bottom_chamfer = 0.3; // [0:0.05:1]

/* [Component pocket: body_side = "top" only] */
// Height of the header's plastic body
header_body_h  = 2.5; // [2:0.05:3.5]
// Pocket depth; header_body_h + pocket_depth is the room under the board (5.5 mm)
pocket_depth   = 3.0; // [0:0.1:5]
// Solid margin kept around each header body. Small here because the buttons and
// some parts sit only about 1.4 mm from the pin centres.
keepout        = 0.1; // [0:0.05:2]
// Footprint kept solid under each header body
header_body_w  = 2.54; // [2.3:0.02:2.8]
// How far the pocket runs past the far end (Maker Port connector overhang)
far_end_clr    = 1.5; // [0:0.1:4]

/* [Markings] */
// Depth of the engraved outline and labels
engrave_depth  = 0.5; // [0:0.1:1.5]
// Preview ghost of the board and header bodies
show_board     = false;

/* [Hidden] */
$fn = 24;
BL = 25.40; BW = 17.78;                 // board body (length along x, width along y)
TONGUE_L = 12.70; TONGUE_W = 12.19;     // PCB USB-A plug
BOARD_R = 1.5;                          // corner radius (estimated from the drawing)
PITCH = 2.54;
ROW_Y = [1.27, BW - 1.27];              // J4 (GP0..GP8), J3 (5V..GP14)
PIN_X0 = (BL - 8*PITCH) / 2;            // 2.54
pins = [for (y = ROW_Y) for (i = [0:8]) [PIN_X0 + i*PITCH, y]];
top = body_side == "top";

module rrect(x0, y0, x1, y1, r) {
    translate([x0 + r, y0 + r]) offset(r = r) square([x1 - x0 - 2*r, y1 - y0 - 2*r]);
}

module board_2d() {
    rrect(0, 0, BL, BW, BOARD_R);
    translate([-TONGUE_L, BW/2 - TONGUE_W/2]) square([TONGUE_L + BOARD_R, TONGUE_W]);
}

module header_bodies_2d() {
    for (p = pins) translate(p) square(header_body_w, center = true);
}

module pocket_2d() {
    difference() {
        // everything between the two pin rows, the full length of the board
        // body and past the far end for the Maker Port connector
        translate([-0.5, ROW_Y[0]]) square([BL + 0.5 + far_end_clr, ROW_Y[1] - ROW_Y[0]]);
        offset(delta = keepout) header_bodies_2d();
    }
}

module pin_hole() {
    translate([0, 0, -1]) cylinder(d = hole_d, h = stand_h + 2);
    translate([0, 0, stand_h - countersink])
        cylinder(d1 = hole_d, d2 = hole_d + 2*countersink + 0.01, h = countersink + 0.01);
    translate([0, 0, -0.01])
        cylinder(d1 = hole_d + 2*bottom_chamfer, d2 = hole_d, h = bottom_chamfer + 0.01);
}

module stand() {
    difference() {
        linear_extrude(stand_h) rrect(-margin, -margin, BL + margin, BW + margin, corner_r);

        for (p = pins) translate(p) pin_hole();

        if (top)
            translate([0, 0, stand_h - pocket_depth])
                linear_extrude(pocket_depth + 1) pocket_2d();

        // board body outline, engraved (the plug tongue hangs past the stand)
        translate([0, 0, stand_h - engrave_depth])
            linear_extrude(engrave_depth + 1) difference() {
                offset(delta = 0.6) rrect(0, 0, BL, BW, BOARD_R);
                offset(delta = 0.2) rrect(0, 0, BL, BW, BOARD_R);
            }

        // "USB" marker in the margin at the USB-plug end
        translate([-margin/2 - 0.1, BW/2, stand_h - engrave_depth])
            linear_extrude(engrave_depth + 1)
                rotate(90) text("USB", size = 2.2, halign = "center", valign = "center",
                                font = "Liberation Sans:style=Bold");

        // board name and variant on the long side face (the J4 side)
        translate([BL/2, -margin + engrave_depth, stand_h/2])
            rotate([90, 0, 0]) linear_extrude(engrave_depth + 1) {
                translate([0, 1.4]) text("MINI USB RP2350", size = 2.0,
                     halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
                translate([0, -1.6]) text(top ? "BODY TOP / PARTS DOWN" : "BODY BOTTOM / PARTS UP",
                     size = 1.8, halign = "center", valign = "center",
                     font = "Liberation Sans:style=Bold");
            }
    }
}

module board_ghost() {
    z0 = stand_h + header_body_h;
    color("green", 0.5) translate([0, 0, z0]) linear_extrude(1.2) board_2d();
    color("white", 0.8)                           // Maker Port connector, roughly
        translate([20.2, 5.3, top ? z0 - 2.9 : z0 + 1.2]) cube([5.7, 7.7, 2.9]);
    for (p = pins) color("black")
        translate([p[0] - header_body_w/2, p[1] - header_body_w/2, stand_h])
            cube([header_body_w, header_body_w, header_body_h]);
}

stand();
if (show_board) %board_ghost();
