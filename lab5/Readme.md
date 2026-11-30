# Lab 5: Edge Detection and Segmentation

## Overview
This lab explores edge detection and basic region segmentation in MATLAB, connecting sharp intensity transitions (high-frequency spatial components) to gradient-based detectors (Sobel, Prewitt, Canny), zero-crossing detection (Laplacian of Gaussian), automatic Otsu thresholding (`graythresh`), and connected-component labeling (`bwlabel`).

---

## Section Breakdown & Results

### 1) Basic Derivative Filters (Sobel, Prewitt)
- Computed binary edge maps using first-derivative gradient operators (`edge(I, 'Sobel')` and `edge(I, 'Prewitt')`) on `peppers.png`.
- Both highlight rapid intensity changes along object boundaries and textures, differing slightly in gradient weighting coefficients.

![Sobel | Prewitt edges](Figure_1.png)

---

### 2) Canny Detector (Multi-Stage)
- Applied the Canny edge detector with low and high hysteresis thresholds `[0.05 0.2]`.
- Combines Gaussian smoothing, gradient magnitude/direction calculation, non-maximum suppression, and dual-threshold hysteresis tracking.

![Canny edges](Figure_2.png)

---

### 3) Laplacian of Gaussian (LoG)
- Detected edges using the Laplacian of Gaussian operator (`edge(I, 'log')`), which smooths with a Gaussian first and locates zero-crossings of the second derivative.
- Produces closed/fine zero-crossing contours sensitive to curvature and fine detail.

![Laplacian of Gaussian edges](Figure_3.png)

---

### 4) Edge Map -> Segmentation (Otsu Threshold)
- Computed an automatic global intensity threshold using Otsu's method (`graythresh(I)`) and binarized the image into a foreground/background mask (`imbinarize(I, level)`).
- Segments brighter regions from darker regions based on pixel intensity distribution.

![Original | Otsu threshold binary mask](Figure_4.png)

---

### 5) Label and Visualize Regions
- Found connected components in the binary mask `BW` using `bwlabel(BW)` and mapped each labeled region to distinct pseudo-colors using `label2rgb(L)`.
- Displays the total count of detected connected regions (`num`) in the figure title.

![Labeled regions](Figure_5.png)

---

## Reflections

1. **Which operator gives the thinnest, cleanest edges?**  
   The **Canny** detector generally produces the thinnest and cleanest edges because **non-maximum suppression** thins broad ridges down to single-pixel-wide edge peaks along the gradient direction, while **hysteresis thresholding** suppresses weak isolated noise responses and keeps coherent contours connected.

2. **Why does Canny outperform simple gradient filters?**  
   Simple gradient operators like Sobel and Prewitt apply basic differentiation with a single threshold and no thinning or contour tracking, making them more susceptible to thick edges, broken boundaries, or noise speckles. Canny pairs noise-smoothing pre-filtering with directional non-maximum suppression for sharp localization and dual-threshold hysteresis for strong signal-to-noise discrimination and edge continuity.

3. **How does Otsu relate to histogram-based thresholding?**  
   Otsu's method is a non-parametric **histogram-based** automatic thresholding algorithm. Using the normalized intensity histogram, it tests candidate thresholds $T$ and selects the one that maximizes **between-class variance** $\sigma_B^2(T)$ (equivalently minimizing **within-class variance** $\sigma_W^2(T)$) between foreground and background pixel classes—finding a statistically optimal split for bimodal or well-separated histograms without manual trial-and-error.
