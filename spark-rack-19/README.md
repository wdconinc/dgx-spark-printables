# 19-inch split rack mount

A **482.6 × 88 mm, 19-inch 2U** version of the [10-inch rack mount](../spark-rack-10/),
printed as **two mirrored halves** that bolt together at the rack centerline.
Each half is **241.3 mm** wide, so it fits on a 250 mm-class print bed
(Prusa MK4, Bambu Lab, Anycubic Kobra and similar). That is a smaller
footprint than the 254 mm-wide 10-inch panel.

Each half carries the same device bay as the 10-inch design: two 80 mm fan
openings, the square-channel floor, back stoppers and the stepped open-top side
walls. A full mount therefore holds **two GB10 systems side by side**. For a
single device, print one holder half and one **blank half**. The blank half is
the panel, the joint wall and a base strip, with no device bay.

| Front (two devices) | Rear |
| --- | --- |
| [![Front view of the 19-inch split mount with two devices and four fans](img/demo_front.png)](img/demo_front.png) | [![Rear view showing both device bays and the bolted center spine](img/demo_rear.png)](img/demo_rear.png) |

| Single device + blank half | Center joint detail |
| --- | --- |
| [![Front view with one holder half and one blank, vented half](img/single_device_front.png)](img/single_device_front.png) | [![Close-up of the inner side walls that form the bolted center joint](img/joint_detail.png)](img/joint_detail.png) |

These images are OpenSCAD previews of the CAD model, not photos of a printed part.

## How the halves join

Each holder bay sits flush against the center edge of its half-panel. The two
inner side walls then meet back to back and form a 10 mm **center spine**
through the full depth of the mount. They are bolted with five M4 bolts:

| Position | Location (Y from panel front, Z from bottom) | Purpose |
| --- | --- | --- |
| Front, upper | Y 17.5, Z 78.5 | Ties the top edge of the panel halves |
| Front, middle | Y 17.5, Z 45 | Ties the panel halves at fan height |
| Floor ×3 | Y 46.9 / 106.9 / 166.9, Z 12.4 | Ties the trays together below the devices |

- The front bolts sit in the 5.5 mm gap between the fan frame and the wall.
  **Fit them before installing the fans**, and use button-head or low-profile
  bolts and plain nuts.
- The floor bolts sit in the side channel next to each wall, below the device
  support height, so their heads and nuts stay clear of the devices.
- The joint holes are teardrop-shaped, with the tip pointing toward the rear.
  This lets them print cleanly in the face-down orientation below.

The halves are mirror images, not identical parts: the holder is not
up/down symmetric, so a rotated copy would not line up. `right_half` is
`left_half` mirrored about the centerline. Instead of exporting it separately,
you can mirror the left STL in the slicer along X.

## Parts and hardware

| File | Contents |
| --- | --- |
| [`dgx_spark_rack_mount_19.scad`](dgx_spark_rack_mount_19.scad) | Parametric source for all parts |
| [`dgx_spark_rack_mount_19_demo.scad`](dgx_spark_rack_mount_19_demo.scad) | Preview with devices, fans, rails and bolts |
| [`dgx_spark_rack_mount_19_left_half.stl`](dgx_spark_rack_mount_19_left_half.stl) | Left holder half (ear at X = 0) |
| [`dgx_spark_rack_mount_19_right_half.stl`](dgx_spark_rack_mount_19_right_half.stl) | Right holder half (mirrored) |
| [`dgx_spark_rack_mount_19_left_blank_half.stl`](dgx_spark_rack_mount_19_left_blank_half.stl) | Left blank half (single-device builds) |
| [`dgx_spark_rack_mount_19_right_blank_half.stl`](dgx_spark_rack_mount_19_right_blank_half.stl) | Right blank half (single-device builds) |
| [`dgx_spark_rack_mount_19.3mf`](dgx_spark_rack_mount_19.3mf) | PrusaSlicer project: left + right holder halves, oriented, on one 256 mm plate |
| [`dgx_spark_rack_mount_19_single.3mf`](dgx_spark_rack_mount_19_single.3mf) | PrusaSlicer project: left holder half + right blank half, same layout |

Hardware for one mount:

- 5 × M4 × 16 mm button-head bolts, 5 × M4 nuts, 5–10 × M4 washers (center joint)
- 8 × rack screws with cage nuts (M6 typical; the 7 × 10 mm slots also take
  M5, 10-32 and 12-24). That is four per ear at the standard 2U positions.
- Per holder half: 2 × 80 × 80 × 25 mm fans and their screws, as for the
  10-inch mount.

## Key dimensions

| | |
| --- | --- |
| Assembled panel | 482.6 × 88 × 5 mm, 2U |
| Rack hole spacing | 465.1 mm (EIA-310), slots 7 × 10 mm |
| Half-panel / print footprint | 241.3 × 88 mm, 187.4 mm tall when printed face down |
| Holder bay per half | 183 mm wide, 41 mm clear of the 450 mm rail opening |
| Device envelope | 150 × 150 × 50.5 mm, 11.5 mm side clearance (same as 10-inch) |
| Device spacing | 33 mm between devices (two 11.5 mm clearances + 10 mm spine) |

## Printing

The two 3MF projects already have both halves placed **front face down** and
side by side, so they fit on a single 256 × 256 mm plate (241.3 × 186 mm). On a
smaller bed, such as 250 × 210 mm, delete one object and print the halves one
at a time. Each object carries per-object overrides: supports on (auto),
3 perimeters, 30 % infill. Pick your own printer and PETG filament profile
after opening; the projects don't include a printer profile, and the
overrides still apply on top of whatever profile you choose. These projects
were exported with PrusaSlicer 2.9, unlike the 10-inch 3MF, which comes from a
Bambu Studio–family slicer.

Print each half **front face down on the bed**, as for the 10-inch mount. The
walls, floor and rails then build vertically, and all fan, vent and rack holes
run vertically through the part. Use PETG, plus supports where your slicer
flags the rounded wall steps. Use the same wall/infill settings as the 10-inch
3MF; it raises infill under the floor rails.

To export other variants, open `dgx_spark_rack_mount_19.scad` and set `part`
to one of the following:
`left_half`, `right_half`, `left_blank_half`, `right_blank_half`, `assembly`, `demo`.
The assembly and demo views use `left_half_type` / `right_half_type`
(`holder` or `blank`). As with the 10-inch model, check `device_width`,
`device_depth`, `device_height` and the clearances against your device before
printing.

```bash
openscad -o dgx_spark_rack_mount_19_left_half.stl -D 'part="left_half"' dgx_spark_rack_mount_19.scad
```

## Status

This design is derived from the printed and tested 10-inch mount, but the
19-inch split version itself has **not yet been printed or load-tested**. The
center joint in particular should be checked on a first print. No turnaround
video exists for it yet.
