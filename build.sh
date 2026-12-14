#!/bin/bash
# Export every printable part of the Periscope feeder to stl/periscope_*.stl, in print orientation.
# The pod, faceplate and sled come from camera_pod.scad and are the same as ../nook-bird-feeder's.
cd "$(dirname "$0")"; mkdir -p stl
for p in frame trough lid flower pod faceplate sled; do
  (timeout 900 openscad -o "stl/periscope_$p.stl" -D "part=\"$p\"" periscope_feeder.scad 2>&1 | grep -iE "warning|error|Simple:" | sed "s/^/periscope_$p: /") &
done; wait
