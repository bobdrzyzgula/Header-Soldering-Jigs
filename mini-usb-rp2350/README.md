# Header soldering stand for the Mini USB RP2350

*Written by Claude at Bob's direction.*

This is a 3D-printed jig that holds generic 0.1" male headers vertical and parallel while you solder them to the "Mini USB RP2350". That's the small RP2350A board with a USB-A plug made from the PCB itself.

**Who makes it:** the board was designed by Nologo (No Name Technology, [nologo.tech](https://www.nologo.tech/product/raspberrypie/RP2350/rp2350usb/rp2350_usb1.html)). It's widely resold under other names, such as Tenstar Robot's "RP2350-USB".

Nologo's page for this board is only on their Chinese site; the English version of the site doesn't list it. A browser's built-in translation (Edge's works well) makes it readable.

![Top views of both stands](mini_usb_rp2350_stand_top_views.png)

## Files

| File | What it is |
|---|---|
| `mini_usb_rp2350_header_stand.scad` | OpenSCAD model. It contains everything and needs no data file. |
| `mini_usb_rp2350_stand_body_bottom.stl` | Stand for mounting the header plastic **under** the board |
| `mini_usb_rp2350_stand_body_top.stl` | Stand for mounting the header plastic **on the component side** |
| `mini_usb_rp2350_stand_top_views.png` | Top views of both versions |

## Geometry source

The dimensions come from the dimension drawing (尺寸图) on Nologo's product page:

- **Board body:** 25.40 × 17.78 mm.
- **USB-A plug tongue:** 12.70 mm long and 12.19 mm wide, centered on one short end.
- **Headers:** two 1×9 rows at 2.54 mm pitch.
  - The rows are 15.24 mm apart, each 1.27 mm in from a long edge.
  - The end pins are 20.32 mm apart, 2.54 mm in from the short edges.

**What the drawing doesn't give:**

- **Part heights:** the drawing doesn't give them, and Nologo's STEP model couldn't be downloaded because their file server's security certificate has expired. So, as with the Pico 2, the component-side version clears the whole area between the rows instead of matching individual parts.
- **Board corner radius:** estimated from the drawing at 1.5 mm. It affects only the engraved outline.

**Pinout (for reference; the stand doesn't need it):**

- **J4:** GP0–GP8, numbered from the USB end.
- **J3:** 5V, GND, 3V3, GP29, GP28, GP27, GP26, GP15, GP14, also numbered from the USB end.

This is from Nologo's schematic. The KiCad library in [`../kicad/`](../kicad/) has the full table and the sources it was checked against.

## Stand design

- **Holes:**
  - through holes drawn at 1.3 mm, in an 8 mm block
  - a 0.4 mm chamfer at the top of each hole and a 0.3 mm chamfer at the bottom
- **Size:** the stand extends 4 mm past the board body on every side. The USB plug tongue overhangs the stand at the end marked "USB", in the air above the stand.
- **Markings:**
  - The board-body outline is engraved on top, with "USB" in the margin at the plug end.
  - The board name and the variant are engraved on the long side face below the J4 row.
- **Mirroring:** the two rows sit at the same positions along the board, so flipping the board component side down moves no holes. The two versions differ only in the pocket.
- **Component-side version (`body_side = "top"`):**
  - The area between the rows is pocketed 3.0 mm deep. With the 2.5 mm header bodies, that leaves 5.5 mm under the board.
  - The pocket runs 1.5 mm past the far end for the Maker Port connector, which overhangs that edge slightly.
- **Keepout around the header bodies:** set to 0.1 mm for this board instead of the usual 0.75 mm. On this board, the RST and BOOT buttons and some parts near the USB end sit only about 1.4 mm from the pin centers. With a 0.75 mm keepout, solid stand would end up under them. The 0.1 mm keepout still supports the full width of each header body.

## Printing

- Print with the top face up. No supports are needed.
- Holes are drawn at 1.3 mm, the size Bob's printed Pico 2 stand needed. If your printer's holes come out tight or loose, adjust `hole_d` in the Customizer (0.05 mm steps).
- Every numeric parameter has a range and step set, so the Customizer keeps decimal values.

## Using the stand

1. Cut two 1×9 header strips. Push them into the stand, **long pins down**, until the plastic bodies sit flat.
2. Lay the board on the short pins with the USB plug toward the "USB" end.
   - In the bottom version, components face up.
   - In the top version, they face down into the pocket.
3. Tack one end pin of each row and check that the board sits flat on both header bodies. If it doesn't, reheat a tack and press the board down. Then tack the other ends, and finally solder the rest.
4. Keep each joint short, about 2 seconds, and skip around the board rather than going down a row in order, so the header plastic doesn't soften.
5. Lift the board straight up off the stand.

## Parameters

| Parameter | Default | Meaning |
|---|---|---|
| `body_side` | `"bottom"` | `"bottom"` or `"top"`: which side of the board the header plastic goes on |
| `hole_d` | 1.3 | Pin hole diameter as drawn |
| `stand_h` | 8.0 | Stand thickness, which is also the hole depth |
| `margin` | 4.0 | How far the stand extends past the board body |
| `corner_r` | 2.0 | Corner radius of the stand |
| `countersink` / `bottom_chamfer` | 0.4 / 0.3 | Hole entry chamfers |
| `header_body_h` | 2.5 | Height of the header's plastic body |
| `pocket_depth` | 3.0 | Pocket depth in the component-side version |
| `keepout` | 0.1 | Solid margin kept around each header body |
| `far_end_clr` | 1.5 | How far the pocket runs past the far end |
| `show_board` | false | Shows a ghost of the board, plug and header bodies in preview |

To export from the command line:

```sh
openscad -D 'body_side="bottom"' -o mini_usb_rp2350_stand_body_bottom.stl mini_usb_rp2350_header_stand.scad
openscad -D 'body_side="top"'    -o mini_usb_rp2350_stand_body_top.stl    mini_usb_rp2350_header_stand.scad
```
