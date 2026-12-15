# Optical registration of plantar footprint images

Code and sample data for the manuscript **"A Comparative Study of Optical Image
Registration Techniques Following the Diabetic Feet Process for the Prevention
of Ulcers"** (under review).

Plantar images taken at different times must be aligned before small
morphological changes of the plantar surface can be compared for the early
detection of diabetic foot ulcers. This repository compares four registration
techniques on flatbed-scanner images of the foot:

| Technique | Type | Transform | Implementation |
|---|---|---|---|
| **CPR**: Control Point Registration | Manual control points | Non-reflective similarity | MATLAB (`matlab/register_cpr.m`) |
| **IBAIR**: Intensity-Based Automatic Image Registration | Intensity (mutual information) | Similarity → affine | MATLAB (`matlab/register_ibair.m`) |
| **AFM**: Automated Feature Matching | SURF features + MSAC | Similarity | MATLAB (`matlab/register_afm.m`) |
| **HCPR**: Homography Control Point Registration | ORB features + RANSAC | Homography (projective) | Python/OpenCV (`python/hcpr.py`) |

Registration quality is measured with the **sum of squared differences (SSD)**
and the **coefficient of correlation (CoC, 100·r)** between the reference image
and each registered image.

## Repository structure

```
matlab/
  pre_filtering.m     Background removal for raw RGB scans (Eq. 1) + median filter
  register_cpr.m      Control Point Registration (interactive, cpselect)
  register_ibair.m    Intensity-based registration (imregister)
  register_afm.m      SURF feature matching + similarity transform
  ssd.m               Sum of squared differences
  run_comparison.m    Runs CPR, IBAIR and AFM on an image pair and prints SSD, CoC and time
python/
  hcpr.py             Homography Control Point Registration (ORB + RANSAC)
  metrics.py          SSD and CoC (equivalent to MATLAB's corr2)
data/
  images/             Pre-filtered reference and moving images (300 dpi)
  hcpr_pair/          Image pair used to test HCPR
```

## Requirements

- **MATLAB** R2018a or later with the Image Processing Toolbox and the Computer
  Vision Toolbox (for CPR, IBAIR and AFM).
- **Python** 3.8 or later for HCPR:

  ```bash
  pip install -r requirements.txt
  ```

## Usage

### HCPR (Python)

```bash
python python/hcpr.py --fixed data/hcpr_pair/fixed.png \
                      --moving data/hcpr_pair/moving.png \
                      --out results/hcpr_registered.png
```

The script prints the estimated homography, the number of inlier matches, SSD,
CoC and the computation time, and saves the registered image. On the sample
pair it gives a CoC of about 98 % (58 % before registration).

Main parameters: ORB with 5000 features, patch size 60, edge threshold 8,
FAST threshold 4 and `WTA_K = 3`; keypoints are only detected inside the foot
mask eroded with a 20 × 20 elliptical element; Lowe's ratio test with 0.7;
RANSAC reprojection threshold of 5 px.

> The original script compared the ORB descriptors with the L2 norm (OpenCV's
> default for `BFMatcher()`). This version uses `NORM_HAMMING2`, which is the
> correct distance for ORB descriptors with `WTA_K = 3`. Use `--norm l2` to
> reproduce the original behaviour.

To compute the metrics for any pair of images of the same size:

```bash
python python/metrics.py reference.png registered.png
```

### CPR, IBAIR and AFM (MATLAB)

From the repository root:

```matlab
addpath matlab
r = run_comparison('data/images/reference.tif', 'data/images/moving_01.tif');
```

CPR opens the Control Point Selection Tool; select corresponding landmarks in
both images (nine points along the edge of the foot were used in the study),
then close the tool. Use `'useCPR', false` to run only the automatic
techniques. For raw RGB scans, add `'prefilter', true` to remove the gray
background first (scale 1/4, threshold 29, 5 × 5 median filter).

## Notes

- The images in `data/` are already pre-filtered and grayscale; do not apply
  `pre_filtering.m` to them (it would remove the whole foot, because it
  discards gray pixels).
- Computation times depend on the hardware. CPR time is not reported because
  it depends on the manual selection of control points.
- RANSAC and MSAC are random; small differences between runs are expected
  (`hcpr.py --seed` fixes OpenCV's random generator).

## License

Code: MIT License (see `LICENSE`). Data: CC BY 4.0 (see `data/README.md`).

## Citation

Citation details will be added once the article is published.
