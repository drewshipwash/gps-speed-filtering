# GPS Speed Filtering

How much steadier does a phone's walking-speed estimate become after smoothing, and how much later does it detect a stop? A five-second trailing average reduced stationary speed fluctuations by roughly half in two outdoor walking trials. It added three seconds of stop-detection delay in one trial and zero in the other.

[Read the project report (PDF)](gps-speed-filtering-report.pdf) · [Download the results (CSV)](results.csv)

## Recordings

An iPhone running [phyphox Location (GPS)](https://phyphox.org/experiment/location-gps/) recorded three trials along the same route. Each recording began and ended with a stationary period. The public CSVs contain elapsed time and local north/east positions in meters, with each walk starting at (0, 0). The original geographic coordinates were converted before publication.

| GPS recording | Samples | Duration | Analysis |
|---|---:|---:|---|
| [Trial 1 CSV](trial-1.csv) | 125 | 105.7 s | Included for reference. Early sampling gaps of about six seconds exceeded the filter window. |
| [Trial 2 CSV](trial-2.csv) | 147 | 103.4 s | Used for both comparisons. |
| [Trial 3 CSV](trial-3.csv) | 154 | 105.5 s | Used for both comparisons. |

## From GPS fixes to filtered speed

![GPS position and time feed a speed estimator and then a five-second trailing moving average](system-diagram.png)

The analysis uses local north and east displacements between consecutive GPS fixes. Dividing the distance traveled by the actual elapsed time gives the raw speed. The filtered speed is the distance traveled in the preceding five seconds divided by five. Interpolating cumulative distance at the beginning of the window handles uneven sample spacing.

![Impulse response of the causal moving average, a rectangular pulse of height one fifth from zero to five seconds](impulse-response.png)

## Results

| Trial | Raw stationary SD | Filtered stationary SD | Reduction | Raw stop | Filtered stop | Extra delay |
|---|---:|---:|---:|---:|---:|---:|
| 2 | 0.107 m/s | 0.048 m/s | 55.6% | 78.4 s | 78.4 s | 0.0 s |
| 3 | 0.051 m/s | 0.025 m/s | 51.0% | 75.5 s | 78.5 s | 3.0 s |

Stationary standard deviation (SD) uses the final 15 seconds of each recording. Starting at 60 seconds, the stop detector finds the first reading below 0.5 m/s for which the observed speed stays below that threshold for at least three seconds. Extra delay compares the two GPS signals. The experiment had no independent timestamp for the physical stop.

### Trial 2

![Trial 2 raw and filtered walking speed over time](trial-2-walk.png)

![Trial 2 stop detail; both signals detect a stop at 78.4 seconds](trial-2-stop.png)

### Trial 3

![Trial 3 raw and filtered walking speed over time](trial-3-walk.png)

![Trial 3 stop detail; the raw signal detects a stop at 75.5 seconds and the filtered signal at 78.5 seconds](trial-3-stop.png)

The full-walk plots show 0–3 m/s so the walking interval is visible. Startup artifacts exceed this display range, particularly in Trial 3.

## Reproduce in MATLAB

Open the repository root as the current folder in MATLAB and run:

```matlab
run_project
```

The scripts use base MATLAB (tested with R2026b). [run_project.m](run_project.m) calls [analyzeWalk.m](analyzeWalk.m) for Trials 2 and 3 and writes four PNG plots plus `results.csv` to the current folder. To rerun only the second trial, enter `analyzeWalk(2)`.

The GPS recordings were collected by Drew Shipwash. The MATLAB plots use those recordings. The two explanatory diagrams were generated with ChatGPT; the report includes the project credits.

