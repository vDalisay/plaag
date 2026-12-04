# Seed 43 frame timings

Final A/B/A/B/A on 2026-12-04, 1080p, rendered on the hidden desktop. "before" is the untouched merge base ab484a4 in a separate copy; "after" is the PACE branch head (M2 ran one commit before the third-stage change, M4 at the head). Each case is a 20-second walk of the late street after its 24-second settle; Other CPU s is the CPU time every other process used during the walk. The [handover](HANDOVER.md) defines each timing.
| Route | Minute | Run | Build | Mean FPS | Mean ms | p95 ms | p99 ms | Worst ms | Physics / Crowd / Colony per tick | Idle / render CPU / GPU per frame | Other CPU s |
|---|---:|---|---|---:|---:|---:|---:|---:|---|---|---:|
| Bands | 20 | M1 | before | 87.2 | 11.47 | 19.57 | 25.02 | 43.36 | 6.20 / 2.76 / 1.83 | 2.59 / 2.15 / 3.11 | 0.7 |
| Bands | 20 | M2 | after | 125.8 | 7.95 | 14.28 | 18.75 | 28.43 | 5.48 / 2.09 / 1.69 | 1.37 / 1.90 / 2.40 | 0.6 |
| Bands | 20 | M3 | before | 99.2 | 10.08 | 17.40 | 21.63 | 30.96 | 5.96 / 2.63 / 1.80 | 2.14 / 2.11 / 2.88 | 0.8 |
| Bands | 20 | M4 | after | 128.6 | 7.78 | 13.90 | 18.63 | 28.76 | 5.13 / 2.00 / 1.59 | 1.39 / 1.96 / 2.36 | 0.7 |
| Bands | 20 | M5 | before | 88.3 | 11.32 | 19.41 | 24.78 | 36.34 | 6.15 / 2.77 / 1.78 | 2.60 / 2.12 / 3.14 | 0.8 |
| Bands | 12 | M1 | before | 66.2 | 15.12 | 23.97 | 32.42 | 45.48 | 6.62 / 2.90 / 2.03 | 2.92 / 2.80 / 4.14 | 2.6 |
| Bands | 12 | M2 | after | 119.0 | 8.40 | 14.36 | 17.99 | 24.58 | 4.96 / 1.82 / 1.55 | 1.44 / 2.10 / 2.60 | 0.8 |
| Bands | 12 | M3 | before | 86.3 | 11.58 | 19.08 | 23.93 | 30.45 | 5.98 / 2.66 / 1.70 | 2.45 / 2.30 / 3.35 | 0.8 |
| Bands | 12 | M4 | after | 123.8 | 8.08 | 13.86 | 18.39 | 27.66 | 4.98 / 1.90 / 1.52 | 1.38 / 2.05 / 2.43 | 0.9 |
| Bands | 12 | M5 | before | 91.0 | 10.99 | 18.61 | 24.23 | 34.63 | 6.00 / 2.61 / 1.79 | 2.46 / 2.14 / 3.04 | 0.7 |
| Bands | 5 | M1 | before | 111.0 | 9.01 | 15.16 | 20.26 | 37.28 | 4.80 / 1.48 / 1.50 | 1.56 / 2.30 / 2.57 | 1.6 |
| Bands | 5 | M2 | after | 132.7 | 7.54 | 12.83 | 16.85 | 23.00 | 4.34 / 1.12 / 1.48 | 1.18 / 2.12 / 2.26 | 0.8 |
| Bands | 5 | M3 | before | 131.3 | 7.62 | 12.72 | 16.64 | 23.34 | 4.23 / 1.26 / 1.38 | 1.35 / 2.15 / 2.26 | 0.6 |
| Bands | 5 | M4 | after | 137.5 | 7.27 | 12.13 | 16.53 | 22.42 | 4.26 / 1.19 / 1.41 | 1.10 / 2.08 / 2.20 | 0.8 |
| Packed | 20 | M1 | before | 147.8 | 6.77 | 12.98 | 17.75 | 24.34 | 4.58 / 1.96 / 1.47 | 1.53 / 1.65 / 2.09 | 0.7 |
| Packed | 20 | M2 | after | 174.4 | 5.73 | 10.71 | 14.56 | 19.55 | 3.93 / 1.36 / 1.38 | 1.05 / 1.63 / 2.03 | 0.9 |
| Packed | 20 | M3 | before | 134.5 | 7.43 | 13.70 | 18.69 | 27.85 | 4.82 / 2.07 / 1.56 | 1.64 / 1.79 / 2.17 | 0.7 |
| Packed | 20 | M4 | after | 183.4 | 5.45 | 10.30 | 13.36 | 19.64 | 3.85 / 1.33 / 1.36 | 1.01 / 1.59 / 2.02 | 0.9 |
| Packed | 12 | M1 | before | 116.7 | 8.57 | 15.63 | 20.30 | 27.45 | 5.15 / 2.18 / 1.63 | 1.80 / 1.94 / 2.39 | 2.5 |
| Packed | 12 | M2 | after | 163.3 | 6.12 | 11.35 | 14.59 | 20.20 | 4.03 / 1.44 / 1.41 | 1.08 / 1.73 / 2.08 | 0.7 |
| Packed | 12 | M3 | before | 137.3 | 7.28 | 13.25 | 16.93 | 27.45 | 4.74 / 2.03 / 1.54 | 1.53 / 1.80 / 2.18 | 0.7 |
| Packed | 12 | M4 | after | 174.2 | 5.74 | 10.65 | 14.15 | 23.26 | 3.89 / 1.36 / 1.37 | 1.00 / 1.68 / 2.04 | 0.7 |
| Packed | 5 | M1 | before | 152.4 | 6.56 | 12.22 | 15.86 | 26.61 | 4.39 / 1.69 / 1.52 | 1.24 / 1.72 / 2.03 | 2.2 |
| Packed | 5 | M2 | after | 182.1 | 5.49 | 9.78 | 12.80 | 23.03 | 3.57 / 1.02 / 1.37 | 0.92 / 1.65 / 2.01 | 0.8 |
| Packed | 5 | M3 | before | 161.3 | 6.20 | 11.41 | 14.67 | 24.91 | 4.29 / 1.65 / 1.49 | 1.15 / 1.70 / 2.02 | 0.7 |
| Packed | 5 | M4 | after | 173.5 | 5.76 | 10.32 | 13.67 | 23.32 | 3.68 / 1.09 / 1.40 | 0.96 / 1.71 / 2.04 | 0.7 |

Astra's earlier A1-A3 runs (in [measurements.jsonl](measurements.jsonl)) were taken on a busier machine and read about 1.6 times slower for the same build, so they are not compared with these.

![Wide street at minute 20 and 12: before on the left, after on the right](walk-before-after.jpg)