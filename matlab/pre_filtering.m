function out = pre_filtering(rgb, scale, threshold, medianSize)
%PRE_FILTERING Remove the gray background of a scanned foot image.
%   OUT = PRE_FILTERING(RGB) resizes the RGB scan, sets to black every pixel
%   whose channels are nearly equal (gray levels: scanner lines, glass edge,
%   shadows, dust) and applies a median filter to each channel, keeping only
%   the (reddish) foot.
%
%   A pixel (i,j) is set to black when
%       |R-G| + |R-B| + |G-B| < threshold
%   which corresponds to Eq. (1) of the manuscript.
%
%   Optional arguments:
%       scale      - resize factor (default 0.25, i.e. 1/4 of the scan)
%       threshold  - gray-level threshold (default 29)
%       medianSize - median filter window (default [5 5])
%
%   NOTE: this filter expects the raw RGB scan. The images in data/images are
%   already filtered and grayscale, so pass them directly to the registration
%   functions (see run_comparison.m, option 'prefilter').

if nargin < 2 || isempty(scale),      scale = 0.25;          end
if nargin < 3 || isempty(threshold),  threshold = 29;        end
if nargin < 4 || isempty(medianSize), medianSize = [5 5];    end

rgb = imresize(rgb, scale);
d = double(rgb);
grayness = abs(d(:,:,1) - d(:,:,2)) + abs(d(:,:,1) - d(:,:,3)) + abs(d(:,:,2) - d(:,:,3));
mask = grayness < threshold;

out = rgb;
for c = 1:3
    ch = out(:,:,c);
    ch(mask) = 0;
    out(:,:,c) = medfilt2(ch, medianSize);
end
end
