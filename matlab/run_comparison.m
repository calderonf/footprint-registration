function results = run_comparison(fixedPath, movingPath, varargin)
%RUN_COMPARISON Register one image pair with CPR, IBAIR and AFM and compare them.
%   RESULTS = RUN_COMPARISON(FIXEDPATH, MOVINGPATH) loads the reference and
%   moving images, registers the moving image with the three MATLAB
%   techniques and reports SSD, CoC (100*corr2) and computation time.
%
%   Name-value options:
%       'prefilter'  - true to apply pre_filtering.m to raw RGB scans
%                      (default false: the images in data/images are
%                      already filtered)
%       'useCPR'     - false to skip the interactive CPR step (default true)
%       'hcprResult' - path to the image produced by python/hcpr.py, to
%                      include HCPR in the table (optional)
%
%   Example (from the repository root):
%       addpath matlab
%       r = run_comparison('data/images/reference.tif', ...
%                          'data/images/moving_01.tif', 'useCPR', false);
%
%   CPR time is not reported because it depends on the manual selection of
%   control points.

p = inputParser;
addParameter(p, 'prefilter', false);
addParameter(p, 'useCPR', true);
addParameter(p, 'hcprResult', '');
parse(p, varargin{:});
opt = p.Results;

fixed  = load_gray(fixedPath,  opt.prefilter);
moving = load_gray(movingPath, opt.prefilter);

names = {}; ssdv = []; cocv = []; tv = [];

if opt.useCPR
    reg = register_cpr(fixed, moving);
    [names, ssdv, cocv, tv] = add_row(names, ssdv, cocv, tv, 'CPR', fixed, reg, NaN);
end

tic; reg = register_ibair(fixed, moving); t = toc;
[names, ssdv, cocv, tv] = add_row(names, ssdv, cocv, tv, 'IBAIR', fixed, reg, t);

tic; reg = register_afm(fixed, moving); t = toc;
[names, ssdv, cocv, tv] = add_row(names, ssdv, cocv, tv, 'AFM', fixed, reg, t);

if ~isempty(opt.hcprResult)
    reg = load_gray(opt.hcprResult, false);
    [names, ssdv, cocv, tv] = add_row(names, ssdv, cocv, tv, 'HCPR', fixed, reg, NaN);
end

results = table(ssdv(:), cocv(:), tv(:), 'VariableNames', {'SSD', 'CoC_percent', 'Time_s'}, ...
                'RowNames', names);
disp(results);
end

function img = load_gray(path, prefilter)
img = imread(path);
if prefilter
    img = pre_filtering(img);
end
if size(img, 3) == 3
    img = rgb2gray(img);
end
end

function [names, ssdv, cocv, tv] = add_row(names, ssdv, cocv, tv, name, fixed, reg, t)
if ~isequal(size(reg), size(fixed))
    error('%s result (%dx%d) and reference (%dx%d) differ in size.', name, ...
          size(reg,1), size(reg,2), size(fixed,1), size(fixed,2));
end
names{end+1} = name;
ssdv(end+1) = ssd(fixed, reg);
cocv(end+1) = 100 * corr2(fixed, reg);
tv(end+1) = t;
end
