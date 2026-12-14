# Slow-mo benchmark: Pi Zero 2 W + Camera Module 3 Wide (2026-12-13, ~09:25 PST, sun)

Run on the bird feeder's Pi (`birdfeeder.local`, rpicam-apps v1.15.0), with `birdcam` stopped for each run and restarted afterwards. Clips were 8–10 s, focus was fixed (`--lens-position 14`), and frame times come from `--save-pts`. The MP4s are remuxed to play at 30 fps, so they play back at 30 ÷ capture fps speed.

## Sensor modes (real)
| mode | max fps | field of view |
|---|---|---|
| 1536×864 | 120.13 | centre crop 3072×1728 (2/3 of the field) |
| 2304×1296 | 56.03 | full field, binned |
| 4608×2592 | 14.35 | full field |

## Results
| run | sensor mode | output | asked | got | dropped-frame gaps | notes |
|---|---|---|---|---|---|---|
| a | 2304×1296 | 1280×720 H.264 | 56 | 40.5 | 150 | |
| k | 2304×1296 | 1280×720 YUV, no encoder | 56 | 44.5 | 87 | camera pipeline limit with no encoding |
| **l** | 2304×1296 | 1280×720 H.264 | **40** | **40.0** | **0** | 3.5 Mb/s |
| b | 1536×864 | 1280×720 H.264 | 120 | 58.8 | 510 | |
| c | 1536×864 | 960×540 H.264 | 120 | 71.9 | 460 | |
| d | 1536×864 | 960×540 H.264, 1/2000 s | 120 | ~72 | — | exposure isn't the limit |
| e | 1536×864 | 960×540 YUV, no encoder | 120 | 81.4 | — | |
| f | 1536×864 | 1536×864 YUV, no encoder | 120 | 63.5 | — | |
| g | 1536×864 | 960×540 H.264, 12 buffers | 120 | 74.3 | — | more buffers barely help |
| h | 1536×864 | 640×360 H.264, 12 buffers | 120 | 87.5 | — | |
| **m** | 1536×864 | 1280×720 H.264 | **60** | **60.1** | **0** | 6.5 Mb/s |
| n | 1536×864 | 960×540 H.264 | 80 | 76.2 | 16 | **rpicam-vid segfaulted** at the end |

Temperature 73.6 °C at the start, 80.1 °C at the peak. `get_throttled` = 0x20000: ARM frequency capping happened during the tests, with no under-voltage.

## Findings
- **120 fps is not reachable on the Zero 2 W.** Even with no encoder at all, its camera pipeline (ISP plus memory bandwidth) tops out at about 80 fps at 960×540 and about 44 fps in the full-field mode. H.264 encoding costs a bit more on top. CPU stayed about 85 % idle, so the limit is the GPU side, not the ARM cores.
- When the Pi can't keep up, rpicam-vid **drops every other frame**: it gives about 60 fps of uneven, jerky timing, not a smooth lower rate. Always ask for a rate it can actually sustain.
- **Sustainable, with zero drops:**
  - **1536×864 crop → 1280×720 @ 60 fps: 2× slow-mo.** This is the best setting. The crop is fine for a hummingbird at ~6 cm (about 100 × 55 mm of view at the bird).
  - 2304×1296 full field → 1280×720 @ 40 fps: only 1.33× slow-mo, but it keeps the full framing.
- **A 1/2000 s shutter is bright enough in morning sun.** The still from clip d is about as bright as the auto-exposure one, so in sun you can get wing-freezing frames at the cost of some sensor gain. Shade or overcast will be noisier. No bird was in frame, so this only covers brightness and noise.
- **Heat:** the pod was already at 74 °C idle at 9:30 am in December, and it reached 80 °C with frequency capping. Sustained high-rate capture in summer sun will throttle. The pod needs shade or venting before anything runs at 60 fps continuously.

## Recommendation for birdcam
Run normally at the current settings, and switch to slow-mo only while a hummingbird visit is in progress. Or, on the hummingbird feeder, run permanently at:

```json
"camera": {"sensor_size": [1536, 864], "main_size": [1280, 720], "fps": 60, ...}
```

Keep the lores motion stream as it is. At 60 fps a clip is about 6.5 Mb/s; set the encoder `framerate` to 60 and tag it for 30 fps playback (or remux like these clips) for 2× slow motion. For real 4×+ slow motion (120–240 fps), you'd need a Pi 5 (its ISP handles 1536×864 @ 120 easily), or a different sensor such as the Global Shutter Camera's cropped high-fps modes.

## Files
- `*.mp4`: the clips, remuxed to play at 30 fps; `*.jpg`: a still at 3 s from each; `*.pts`: frame timestamps (ms); `*.log`: rpicam-vid output.
