function [registered, scale, thetaDeg] = register_afm(fixed, moving)
%REGISTER_AFM Automated Feature Matching (rotation and scale recovery).
%   Detects SURF features in both images, matches their descriptors, and
%   estimates a similarity transform with MSAC (a RANSAC variant) to remove
%   outliers. Returns the registered image and the recovered scale and
%   rotation angle (degrees) of the moving image.
%
%   FIXED and MOVING must be grayscale images. Requires the Computer Vision
%   Toolbox.

ptsFixed  = detectSURFFeatures(fixed);
ptsMoving = detectSURFFeatures(moving);
[featFixed,  validFixed]  = extractFeatures(fixed,  ptsFixed);
[featMoving, validMoving] = extractFeatures(moving, ptsMoving);

pairs = matchFeatures(featFixed, featMoving);
matchedFixed  = validFixed(pairs(:,1));
matchedMoving = validMoving(pairs(:,2));

tform = estimateGeometricTransform(matchedMoving, matchedFixed, 'similarity');

Tinv = tform.invert.T;
ss = Tinv(2,1);
sc = Tinv(1,1);
scale = sqrt(ss^2 + sc^2);
thetaDeg = atan2(ss, sc) * 180 / pi;

registered = imwarp(moving, tform, 'OutputView', imref2d(size(fixed)));
end
