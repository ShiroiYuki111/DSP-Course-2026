# Low-Light Image Enhancement with Pretrained Network

## Overview
This project uses MATLAB's pretrained low-light enhancement network (`trainedLowLightCameraPipelineNet`) to enhance low-light images (`Example_03.png`) and compare the input, simulated dark/noisy image, and enhanced output side by side.

## Changes Made
- **Input Image:** Updated `imread` to load `Example_03.png` (and ensured 3-channel RGB formatting before resizing to `512x512`).
- **Process Improvement:** Changed `darkFactor` from `0.03` to `0.06` to retain slightly more baseline signal in dark regions, and applied a light `imsharpen` pass (`Amount = 0.4`, `Radius = 1.0`) to the enhanced output to improve edge and text clarity.
- **Output Export:** Saved the side-by-side comparison figure as `enhanced_result.png`.

## Results
![Low-Light Enhancement Comparison](enhanced_result.png)

## Files
- `low_light_enhancement.m` — MATLAB script for model setup, enhancement, and visualization.
- `Example_03.png` — Input image.
- `enhanced_result.png` — Side-by-side comparison output.
- `README.md` — Description of changes and results.
