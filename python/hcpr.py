"""Homography Control Point Registration (HCPR) for plantar footprint images.

Control points are detected automatically with ORB inside an eroded mask of the
foot, matched with a brute-force matcher and Lowe's ratio test, and used to
estimate a homography with RANSAC. The moving image is then warped onto the
fixed image.

Example
-------
    python python/hcpr.py --fixed data/hcpr_pair/fixed.png \
                          --moving data/hcpr_pair/moving.png \
                          --out results/hcpr_registered.png
"""

import argparse
import time
from pathlib import Path

import cv2
import numpy as np

from metrics import coc, ssd


def load_gray(path):
    """Read an image as 8-bit grayscale (PNG/TIFF) or from a whitespace-separated text matrix."""
    path = Path(path)
    if path.suffix.lower() == ".txt":
        img = np.loadtxt(path)
    else:
        img = cv2.imread(str(path), cv2.IMREAD_GRAYSCALE)
        if img is None:
            raise FileNotFoundError(path)
    return np.clip(img, 0, 255).astype(np.uint8)


def foot_mask(img, erosion_size=20):
    """Binary mask of the foot (non-zero pixels after pre-filtering), eroded to avoid the border."""
    mask = np.where(img > 0, 255, 0).astype(np.uint8)
    kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (erosion_size, erosion_size))
    return cv2.erode(mask, kernel)


def hcpr(fixed, moving, n_features=5000, ratio=0.7, ransac_threshold=5.0, erosion_size=20, norm="hamming2"):
    """Register `moving` onto `fixed`. Returns (registered image, 3x3 homography, number of inlier matches)."""
    orb = cv2.ORB_create(nfeatures=n_features, edgeThreshold=8, fastThreshold=4,
                         patchSize=60, WTA_K=3)
    kp_f, des_f = orb.detectAndCompute(fixed, foot_mask(fixed, erosion_size))
    kp_m, des_m = orb.detectAndCompute(moving, foot_mask(moving, erosion_size))
    if des_f is None or des_m is None:
        raise RuntimeError("No ORB features detected in one of the images.")

    # WTA_K = 3 produces descriptors that should be compared with NORM_HAMMING2.
    # norm="l2" reproduces the original 2019 script, which used BFMatcher() with its default L2 norm.
    matcher = cv2.BFMatcher(cv2.NORM_HAMMING2 if norm == "hamming2" else cv2.NORM_L2)
    good = [m for m, n in (p for p in matcher.knnMatch(des_f, des_m, k=2) if len(p) == 2)
            if m.distance < ratio * n.distance]
    if len(good) < 4:
        raise RuntimeError(f"Only {len(good)} good matches; at least 4 are needed for a homography.")

    dst_pts = np.float32([kp_f[m.queryIdx].pt for m in good]).reshape(-1, 1, 2)
    src_pts = np.float32([kp_m[m.trainIdx].pt for m in good]).reshape(-1, 1, 2)
    H, inliers = cv2.findHomography(src_pts, dst_pts, cv2.RANSAC, ransac_threshold)
    if H is None:
        raise RuntimeError("Homography estimation failed.")

    registered = cv2.warpPerspective(moving, H, (fixed.shape[1], fixed.shape[0]))
    return registered, H, int(inliers.sum())


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--fixed", required=True, help="reference image (PNG, TIFF or .txt matrix)")
    ap.add_argument("--moving", required=True, help="image to register")
    ap.add_argument("--out", default="results/hcpr_registered.png", help="where to save the registered image")
    ap.add_argument("--norm", choices=["hamming2", "l2"], default="hamming2",
                    help="descriptor distance; 'l2' reproduces the original script used in the paper")
    ap.add_argument("--seed", type=int, default=0, help="random seed for RANSAC")
    args = ap.parse_args()

    cv2.setRNGSeed(args.seed)
    fixed, moving = load_gray(args.fixed), load_gray(args.moving)

    t0 = time.perf_counter()
    registered, H, n_inliers = hcpr(fixed, moving, norm=args.norm)
    elapsed = time.perf_counter() - t0

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(out), registered)

    print("Homography:\n", np.array2string(H, precision=4, suppress_small=True))
    print(f"Inlier matches : {n_inliers}")
    print(f"SSD            : {ssd(fixed, registered):.4e}")
    print(f"CoC            : {coc(fixed, registered):.2f} %")
    print(f"Time           : {elapsed:.3f} s")
    print(f"Saved          : {out}")


if __name__ == "__main__":
    main()
