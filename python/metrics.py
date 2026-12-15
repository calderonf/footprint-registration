"""Similarity metrics used to compare registration techniques.

SSD: sum of squared differences between two grayscale images (lower is better).
CoC: Pearson correlation coefficient between two images, in percent (100 * r),
     equivalent to MATLAB's 100*corr2(A, B).

Usage as a script:
    python python/metrics.py reference.png registered.png
"""

import sys

import numpy as np


def ssd(a, b):
    a = np.asarray(a, dtype=np.float64)
    b = np.asarray(b, dtype=np.float64)
    return float(np.sum((a - b) ** 2))


def coc(a, b):
    a = np.asarray(a, dtype=np.float64).ravel()
    b = np.asarray(b, dtype=np.float64).ravel()
    a -= a.mean()
    b -= b.mean()
    return float(100.0 * np.sum(a * b) / np.sqrt(np.sum(a * a) * np.sum(b * b)))


if __name__ == "__main__":
    import cv2

    if len(sys.argv) != 3:
        sys.exit(__doc__)
    img1 = cv2.imread(sys.argv[1], cv2.IMREAD_GRAYSCALE)
    img2 = cv2.imread(sys.argv[2], cv2.IMREAD_GRAYSCALE)
    if img1 is None or img2 is None:
        sys.exit("Could not read one of the images.")
    if img1.shape != img2.shape:
        sys.exit(f"Images must have the same size: {img1.shape} vs {img2.shape}")
    print(f"SSD = {ssd(img1, img2):.4e}")
    print(f"CoC = {coc(img1, img2):.2f} %")
