# Periscope: a 3D-printed hummingbird feeder with a camera inside

A hanging hummingbird feeder built around a Raspberry Pi camera. The camera looks out of the feeder's nose, down at three red flower ports. A bird feeding there faces the lens from about 6.5 cm away. It records motion-triggered clips, and an AI model names the species.

<img src="photos/feeder.jpg" alt="The finished feeder hanging from a cable, camera pod under its visor, three red flower ports on the lid" width="420">

| Render | Side view | Flower port | Vents (section) |
|---|---|---|---|
| ![](render/periscope.png) | ![](render/periscope_side.png) | ![](render/periscope_flower.png) | ![](render/periscope_vents.png) |

## What it is
- **Feeder:** a ~140 mL nectar trough, shaped like a slim keel, hangs under a tube that holds the camera. The trough is clear PETG, so you can see the nectar level. It slides out forward for cleaning, and lugs on its underside hold it in place. A lid with a finger notch closes the top.
- **Ports:** three flowers (17.6 mm across, ø4.5 mm holes) press onto bosses on the lid. Print them in red: hummingbirds key on red, so the nectar can stay undyed. The holes are too small and too deep for honeybees. An arched perch rings the front of the ports.
- **Camera pod:** a Raspberry Pi Zero 2 W and a Camera Module 3 Wide in a twist-lock (bayonet) pod. The pod also fits a companion seed feeder, so one camera can move between the two. The lens tilts down 22°. The bird's head is 66 mm away, and the Wide lens focuses from 50 mm.
- **Weather and heat:** every vent is on the underside, so rain can't fall in. The slots in the pod line up with channels in the dock. They're narrow to keep wasps out. There's room for a 20 × 20 × 14 mm heatsink on the Pi.
- **Balance:** the eyelet sits over the centre of mass at half full. The feeder weighs 464 g full and 308 g empty, and hangs within ±2.1° of level from full to empty (`balance.py` computes this).

## Files
| File | What |
|---|---|
| `periscope_feeder.scad` | OpenSCAD source. Set `part` to `frame`, `trough`, `lid`, `flower`, `flowers`, `pod`, `faceplate`, `sled`, `assembly` or `exploded`. |
| `camera_pod.scad` | The shared camera pod, dock and bayonet. |
| `build.sh` | Exports every printable part to `stl/` in print orientation. |
| `stl/` | Ready-to-print STLs. |
| `balance.py` | Mass, centre of mass and hang angle (full, half, empty) from the geometry. |
| `tests/slowmo-2026-12-13/` | Benchmark of the slow-motion modes the Pi Zero 2 W can actually sustain ([report](tests/slowmo-2026-12-13/REPORT.md)). |
| `AGENTS.md` | Full design notes: geometry, clearances, print settings, camera settings. |

## Printing
Designed for an Elegoo Centauri Carbon, sliced in ElegooSlicer. Use PETG or ASA. None of the parts need supports.

| Part | Material | Orientation / settings |
|---|---|---|
| frame | white PETG/ASA | standing on its back face |
| trough | **clear PETG** | upright; watertight: many wall loops and 0 % infill (or ≥ 5 walls + 100 % infill); test with water |
| lid | any colour (leaf green) | flat, bosses up |
| flower ×3 | **red PETG** | flat side down; press-fit onto the lid bosses |
| pod, faceplate, sled | PETG/ASA | as exported |

Hardware: Raspberry Pi Zero 2 W, Camera Module 3 **Wide** (the standard module can't focus this close), a short 22→15-pin camera ribbon, a 90° USB-C → micro-USB adapter, M2/M2.5 self-tapping screws, and a USB-C cable that runs up the hanging chain. There's no ant moat built in, so hang the feeder below a commercial one.

## Camera software
The Pi runs `birdcam`, the same service as the companion seed feeder:
- It watches a low-resolution stream for motion, with motion inside a region around the flowers as the trigger, and records 1080p30 H.264 clips with 3 s of pre-roll.
- Gemini checks each visit and names the species. In this feeder the prompts describe the flower ports and hummingbird field marks: iridescent gorgets, and Anna's vs Allen's/Rufous. Visiting seed-eaters such as juncos still get named correctly.
- It reports to Home Assistant over MQTT.
- Focus is fixed at 15 dioptres (≈ 67 mm).
- Visits show up in a web gallery. Its **Live** button (or HA's Live view switch) streams the camera for 5 minutes at a time.
- Power is a USB cable to the Pi. A solar panel and a cheap power bank didn't work: the bank cut its output whenever the panel's charge came or went, and the Pi kept rebooting. The planned solar setup is a power-manager board with 18650 cells (see `AGENTS.md`).

For true slow motion, the benchmark shows the Zero 2 W tops out at 60 fps (cropped) or 40 fps (full field), so 4× and beyond needs a Pi 5. Wings beat at 50–80 Hz, so no frame rate here freezes them, and the blur looks natural.

## Care
Mix nectar at 1 part sugar to 4 parts water. Change it every 2–3 days, or daily in heat. Printed layer lines hold residue, so scrub with a bottle brush and hot water. Don't put PETG in a dishwasher.
