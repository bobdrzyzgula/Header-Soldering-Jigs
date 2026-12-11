# Header soldering stand for the Raspberry Pi Pico W

*Written by Claude at Bob's direction.*

This is a 3D-printed jig that holds generic 0.1" male headers vertical and parallel while you solder them to a Raspberry Pi Pico W (RP2040 with the CYW43439 wireless chip). It's the Pico 2 stand with one important change: on the Pico W, the 3-pin debug header is in the middle of the board, not at the edge.

![Top views: header plastic under the board (left), on the component side (right)](pico_w_stand_top_views.png)

## Files

| File | What it is |
|---|---|
| `pico_w_header_stand.scad` | OpenSCAD model. It contains everything and needs no data file. |
| `pico_w_stand_body_bottom.stl` | Stand for mounting the header plastic **under** the board (normal Pico mounting) |
| `pico_w_stand_body_top.stl` | Stand for mounting the header plastic **on the component side** |
| `pico_w_stand_top_views.png` | Top views of both versions |

## Geometry source

The dimensions come from the *Raspberry Pi Pico W Datasheet* (RP-008312-DS-3, release 8, 19 November 2026): Figure 3, "The dimensions of the Pico W", and Figure 4, the pin numbering.

- **Same as the Pico 2:**
  - the 51 × 21 × 1 mm single-sided board
  - the 2 × 20 main pins: 2.54 mm pitch with 1 mm holes, rows 17.78 mm apart and 1.61 mm in from the long edges, end pins 1.37 mm in from the short edges
  - the four 2.1 mm mounting holes
  - the micro-USB connector, 8 mm wide and overhanging the top edge by 1.3 mm
- **Different: the debug (SWD) header.** It has 3 pins at 2.54 mm pitch, in the middle of the board.
  - The pin centers are 19.8 mm from the far (antenna) end.
  - The center pin is 7.3759 mm in from the right-hand edge, so 13.624 mm from the pin-1 edge.
  - Seen from the component side with the USB end up, the pins are SWCLK, GND, SWDIO from left to right.
- **Antenna keep-out:** a 14 × 9 mm area at the far end where nothing should sit on a carrier board. It doesn't affect soldering headers, so the stand ignores it. The KiCad footprint includes it.

Raspberry Pi publishes a STEP model of the Pico W, but the datasheet drawing was enough. As with the Pico 2, the component-side version clears the whole area between the pin rows instead of matching individual parts.

## Stand design

- **Holes:**
  - through holes drawn at 1.3 mm, in an 8 mm block
  - a 0.4 mm chamfer at the top of each hole and a 0.3 mm chamfer at the bottom
- **Size:** the stand extends 4 mm past the board on three sides and 6.5 mm at the USB end, which makes room for the USB cutout and the "USB" mark.
- **Markings:** the board outline is engraved on top, and the variant name is engraved on the left long face.
- **Mirroring:** the 40 main pins are symmetric about the board's long axis, but the debug header is off-center. Flipping the board component side down moves the debug header to the other side, so the component-side version mirrors its three holes to match.
- **Component-side version (`body_side = "top"`):**
  - Everything between the two pin rows is pocketed 2.5 mm deep. With the 2.5 mm header bodies, that leaves 5 mm under the board for the parts.
  - The pocket runs past the top edge of the board to clear the overhanging micro-USB connector.
  - 0.75 mm of solid surface is kept around every header body. The debug header sits on an island inside the pocket.
- **No debug header:** set `include_debug = false` to drop its holes. You'd do this, for example, if you'll fit the 3-pin JST connector used on the Pico WH instead.

## Printing

- Print with the top face up. No supports are needed.
- Holes are drawn at 1.3 mm, the size Bob's printed Pico 2 stand needed. If your printer's holes come out tight or loose, adjust `hole_d` in the Customizer (0.05 mm steps).
- Every numeric parameter has a range and step set, so the Customizer keeps decimal values.

## Using the stand

1. Cut header strips to 1×20, 1×20 and 1×3 (debug). Push them into the stand, **long pins down**, until the plastic bodies sit flat.
2. Lay the Pico W on the short pins with the USB end toward the "USB" mark. In the bottom version, components face up. In the top version, they face down into the pocket.
3. Tack one end pin of each row and check that the board sits flat on all the header bodies. If it doesn't, reheat a tack and press the board down. Then tack the other ends, and finally solder the rest.
4. Keep each joint short, about 2 seconds, and skip around the board rather than going down a row in order, so the header plastic doesn't soften.
5. Lift the board straight up off the stand.

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `body_side` | `"bottom"` | `"bottom"` or `"top"`: which side of the board the header plastic goes on |
| `include_debug` | true | Include holes for the 3-pin debug header |
| `hole_d` | 1.3 | Pin hole diameter as drawn |
| `stand_h` | 8.0 | Stand thickness, which is also the hole depth |
| `margin` / `usb_margin` | 4.0 / 6.5 | How far the stand extends past the board / at the USB end |
| `pocket_depth` | 2.5 | Pocket depth in the component-side version |
| `keepout` | 0.75 | Solid margin kept around each header body |
| `usb_overhang` / `usb_w` / `usb_clr` | 1.3 / 8.0 / 1.0 | USB connector overhang, width, and the clearance cut around it |
| `show_board` | false | Shows a ghost of the board and header bodies in preview |

To export from the command line:

```sh
openscad -D 'body_side="bottom"' -o pico_w_stand_body_bottom.stl pico_w_header_stand.scad
openscad -D 'body_side="top"'    -o pico_w_stand_body_top.stl    pico_w_header_stand.scad
```
