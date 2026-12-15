function [registered, tform] = register_cpr(fixed, moving)
%REGISTER_CPR Control Point Registration (manual, semi-automatic).
%   Opens MATLAB's Control Point Selection Tool (cpselect) so the user picks
%   corresponding landmarks (e.g., skin-fold intersections, toe tips) in both
%   images. A non-reflective similarity transform (translation, rotation and
%   isotropic scale) is fitted to the points and applied to MOVING.
%
%   Requires the Image Processing Toolbox. In the study, nine points were
%   selected along the edges of the foot.

[movingPts, fixedPts] = cpselect(moving, fixed, 'Wait', true);
tform = fitgeotrans(movingPts, fixedPts, 'NonreflectiveSimilarity');
registered = imwarp(moving, tform, 'OutputView', imref2d(size(fixed)));
end
