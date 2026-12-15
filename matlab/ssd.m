function value = ssd(img1, img2)
%SSD Sum of squared differences between two images of the same size.
d = double(img1) - double(img2);
value = sum(d(:).^2);
end
