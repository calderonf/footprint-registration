function [registered, tformSimilarity] = register_ibair(fixed, moving)
%REGISTER_IBAIR Intensity-Based Automatic Image Registration.
%   Uses MATLAB's 'multimodal' configuration (Mattes mutual information
%   metric, one-plus-one evolutionary optimizer). The optimizer's initial
%   radius is divided by 3.5 and the maximum number of iterations is set to
%   600. A similarity transform is estimated first and used as the initial
%   condition of the final affine registration.
%
%   FIXED and MOVING must be grayscale images. Requires the Image Processing
%   Toolbox.

[optimizer, metric] = imregconfig('multimodal');
optimizer.InitialRadius = optimizer.InitialRadius / 3.5;
optimizer.MaximumIterations = 600;

tformSimilarity = imregtform(moving, fixed, 'similarity', optimizer, metric);
registered = imregister(moving, fixed, 'affine', optimizer, metric, ...
                        'InitialTransformation', tformSimilarity);
end
