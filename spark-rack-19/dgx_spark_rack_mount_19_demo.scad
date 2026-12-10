/*
 * Demo view: 19-inch split rack mount with two 150 x 150 x 50.5 mm DGX Spark
 * mockups, four rear-mounted 80 x 80 x 25 mm fan mockups, the joint bolts and
 * the rack rails.
 *
 * This file is for visualization only. Export the printable halves from
 * dgx_spark_rack_mount_19.scad instead. Set right_half_type = "blank" there to
 * preview the single-device configuration.
 */

part_override = "demo";
include <dgx_spark_rack_mount_19.scad>
