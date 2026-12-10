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
- The joint holes are teardrop-shaped, with the tip pointing up in the chosen
  print orientation so they print cleanly without support. It points toward
  the rear for face-down printing and toward the top for flat-bottom printing
  (see [Printing](#printing)).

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
| [`dgx_spark_rack_mount_19.3mf`](dgx_spark_rack_mount_19.3mf) | Face down: left + right holder halves on one 256 mm plate |
| [`dgx_spark_rack_mount_19_single.3mf`](dgx_spark_rack_mount_19_single.3mf) | Face down: left holder half + right blank half on one 256 mm plate |
| [`dgx_spark_rack_mount_19_flat_left_half.3mf`](dgx_spark_rack_mount_19_flat_left_half.3mf) | Flat bottom: left holder half |
| [`dgx_spark_rack_mount_19_flat_right_half.3mf`](dgx_spark_rack_mount_19_flat_right_half.3mf) | Flat bottom: right holder half |
| [`dgx_spark_rack_mount_19_flat_right_blank_half.3mf`](dgx_spark_rack_mount_19_flat_right_blank_half.3mf) | Flat bottom: right blank half |
| [`make_print_files.py`](make_print_files.py) | Rebuilds all 3MF projects (and, with `--stl`, the STLs) |

The STLs are in the assembled orientation with face-down teardrops. For
flat-bottom printing, use the flat 3MF projects, or export STLs with
`print_orientation = "flat_bottom"` (see below).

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
| Half-panel / print footprint | Face down: 241.3 × 88 mm, 187.4 mm tall. Flat bottom: 241.3 × 187.4 mm, 88 mm tall |
| Holder bay per half | 183 mm wide, 41 mm clear of the 450 mm rail opening |
| Device envelope | 150 × 150 × 50.5 mm, 11.5 mm side clearance (same as 10-inch) |
| Device spacing | 33 mm between devices (two 11.5 mm clearances + 10 mm spine) |

## Printing

The halves print in either of two orientations. Both are supported by the
`print_orientation` option and have their own 3MF projects. Use PETG in
either case.

| | Face down (`face_down`, default) | Flat bottom (`flat_bottom`) |
| --- | --- | --- |
| On the bed | Front face | Floor, panel edge and walls, as assembled |
| Footprint, height | 241.3 × 88 mm, 187.4 mm tall | 241.3 × 187.4 mm, 88 mm tall |
| Per 256 mm plate | Both halves | One half |
| Supports | Automatic, under the floor rails and back stoppers | Only inside the tops of the two fan openings (enforcers) |
| Front face | Smooth bed finish, round holes | Layer lines; small holes print sideways |
| Layer direction vs. load | Floor cantilever loads across layers | Floor cantilever loads along layers |
| 3MF projects | `dgx_spark_rack_mount_19.3mf`, `..._single.3mf` | `..._flat_left_half.3mf`, `..._flat_right_half.3mf`, `..._flat_right_blank_half.3mf` |

Face down matches the 10-inch model and gives the best front face. Flat
bottom is the shorter print with much less support material. Strength is
adequate either way: at the weight of a GB10 system, layer adhesion is not the
limiting factor. The only geometry that changes between the two is the
direction of the joint-hole teardrops.

**About the 3MF projects.** Parts are already oriented and centered on a
256 × 256 mm plate. On a smaller bed, such as 250 × 210 mm, print the
face-down halves one at a time by deleting one object. The flat-bottom halves
need at least 241.3 × 187.4 mm.

Settings are stored per object, so they apply on top of whatever printer and
filament profile you select after opening; the projects don't include a
printer profile. All objects use 3 perimeters and 30 % infill.

- Face-down objects have automatic supports switched on.
- Flat-bottom objects have automatic supports switched off. A support
  enforcer covers the upper half of each fan opening, so the only supports
  sit inside the openings plus about 1 mm behind the panel. Automatic
  supports would also build against the front face and the joint wall. The
  blank half needs no supports.

The projects were exported with PrusaSlicer 2.9, unlike the 10-inch 3MF, which
comes from a Bambu Studio–family slicer. Run `python3 make_print_files.py` to
rebuild them after changing the source; it needs `openscad` and
`prusa-slicer`.

**Exporting from OpenSCAD.** Open `dgx_spark_rack_mount_19.scad` and set
`part` to one of the following:
`left_half`, `right_half`, `left_blank_half`, `right_blank_half`, `assembly`,
`demo`, `left_fan_support_enforcer`, `right_fan_support_enforcer`.
Also set `print_orientation` to `face_down` or `flat_bottom`. Parts are always
exported in the assembled orientation; rotate them in the slicer to match. For
flat-bottom printing in another slicer, load the matching
`*_fan_support_enforcer` STL as a support enforcer, and leave automatic
supports off. The assembly and demo views use `left_half_type` /
`right_half_type` (`holder` or `blank`). As with the 10-inch model, check
`device_width`, `device_depth`, `device_height` and the clearances against
your device before printing.

```bash
openscad -o left_half_flat.stl -D 'part="left_half"' -D 'print_orientation="flat_bottom"' dgx_spark_rack_mount_19.scad
```

## Status

This design is derived from the printed and tested 10-inch mount, but the
19-inch split version itself has **not yet been printed or load-tested**. The
center joint in particular should be checked on a first print. No turnaround
video exists for it yet.
