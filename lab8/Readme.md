# Hybrid Traditional + AI Computer Vision Pipeline

## Overview
This assignment combines a classical color-based segmentation method (**K-Means clustering in CIE $L^*a^*b^*$ color space**) with a pre-trained deep learning classifier (**SqueezeNet CNN**) in MATLAB to isolate a region of interest before classification and analyze the trade-offs of a hybrid pipeline.

---

## Section Breakdown & Results

### 1) Load Image and AI Network
- Loaded `peppers.png` as a color image (`targetImage`) and instantiated MATLAB's pre-trained **SqueezeNet** convolutional neural network (`net = squeezenet`).
- SqueezeNet is a lightweight CNN architecture that takes `227 x 227 x 3` RGB inputs and outputs class predictions and probabilities across ImageNet categories.

---

### 2) Traditional Method (Color Segmentation using K-Means)
- Converted `targetImage` from RGB to perceptually uniform **$L^*a^*b^*$** color space (`rgb2lab`) and extracted the chromaticity channels (`a*` and `b*`) as single-precision values (`im2single`).
- Grouped pixels into `2` color clusters via `imsegkmeans(ab, 2)`, formed a binary mask (`pixelLabels == 2`), and zeroed out masked-out background pixels to produce `isolatedObject`.

---

### 3) AI Method (Image Classification)
- Read the network's required input dimensions (`net.Layers(1).InputSize`, `227 x 227 x 3`), resized `isolatedObject` using `imresize`, and ran inference via `[YPred, probs] = classify(net, resizedObject)`.

---

### 4) Results Analysis & Hybrid Comparison
- Visualized the original image, K-Means binary mask, masked/isolated region, and resized `227 x 227` network input in a `2 x 2` subplot grid, printing the top predicted class and confidence score.

![Hybrid Pipeline Images](Figure_1.png)

---

## Discussion & Reflections

1. **How Traditional Pre-Processing Helps the AI Classifier**  
   Cluttered backgrounds or distracting colors can bias a CNN toward irrelevant context. Masking out background regions first focuses the network's spatial features on the segmented foreground region, reducing background interference.

2. **Limitations of a Simple K-Means + CNN Hybrid**  
   - **Arbitrary Cluster ID (`pixelLabels == 2`):** K-Means cluster indices are not guaranteed to always assign index `2` to the main foreground object across different images or runs.
   - **Hard Black Masking & Resizing Artifacts:** Setting background pixels abruptly to `0` creates sharp artificial boundaries that can affect convolutional activations, and resizing without aspect-ratio padding can slightly distort object proportions.
   - **Segmentation Errors:** If color segmentation splits an object or includes noisy background patches, those errors propagate directly into the CNN classification stage.

3. **Potential Improvements**  
   - Automatically select the target cluster based on object/region heuristics (such as center proximity or expected region area) and refine the mask with morphological opening/closing (`imopen` / `imclose`).
   - Compare classification predictions and confidence scores on the raw unsegmented image versus the segmented input to quantify when pre-processing helps or hurts.
