# Data

Plantar images acquired with a modified flatbed scanner (CanoScan LiDE 100,
300 dpi, 24-bit RGB) with a 6 mm protective glass. Volunteers sat in front of
the scanner, which was placed on the floor, and each foot was scanned
separately at 19° with respect to the body midline.

All images are **already pre-filtered** (gray background removed with Eq. (1)
of the paper and converted to grayscale). They contain no personal data, and
all file metadata has been removed.

| File | Size (px) | Description |
|---|---|---|
| `images/reference.tif` | 2531 × 2975 | Reference ("fixed") image of a left foot |
| `images/moving_01.tif` | 2531 × 3022 | Second acquisition of the same foot, to be registered onto the reference |
| `images/moving_04.tif` | 2334 × 2728 | Third acquisition of the same foot |
| `hcpr_pair/fixed.png` | 511 × 702 | Fixed image used to test HCPR |
| `hcpr_pair/moving.png` | 511 × 702 | Moving image used to test HCPR (rotated and displaced foot) |

`hcpr_pair/*.png` are lossless conversions of the 8-bit matrices
(`fixed.txt`, `moved.txt`) used by the original HCPR script; `python/hcpr.py`
also accepts the `.txt` format.

The raw RGB scans of the study are not included.

## License

The images are released under the
[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
license.
