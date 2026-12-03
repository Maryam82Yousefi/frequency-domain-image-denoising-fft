clc;
clear;
close all;

[file,path] = uigetfile({'*.jpg;*.png;*.bmp;*.tif','Image Files'});


img = imread(fullfile(path,file));

if size(img,3)==3
    img = rgb2gray(img);
end

img = im2double(img);

noisy = imnoise(img,'gaussian',0,0.01);


F = fft2(noisy);
F_shift = fftshift(F);


Magnitude = log(1 + abs(F_shift));
Phase = angle(F_shift);


[M,N] = size(noisy);

[u,v] = meshgrid(-N/2:N/2-1,-M/2:M/2-1);

D = sqrt(u.^2 + v.^2);


D0 = input('Enter Cutoff Frequency (Example:20 40 60 80): ');


H_ideal = double(D <= D0);


n = 2;
H_butter = 1 ./ (1 + (D./D0).^(2*n));


H_gaussian = exp(-(D.^2)/(2*(D0^2)));


G1 = H_ideal .* F_shift;
G2 = H_butter .* F_shift;
G3 = H_gaussian .* F_shift;


ideal = real(ifft2(ifftshift(G1)));
butter = real(ifft2(ifftshift(G2)));
gaussian = real(ifft2(ifftshift(G3)));


figure('Name','Frequency Domain Filtering','NumberTitle','off');

subplot(2,4,1)
imshow(img,[])
title('Original Image')

subplot(2,4,2)
imshow(noisy,[])
title('Noisy Image')

subplot(2,4,3)
imshow(Magnitude,[])
title('Magnitude Spectrum')

subplot(2,4,4)
imshow(mat2gray(Phase))
title('Phase Spectrum')

subplot(2,4,5)
imshow(ideal,[])
title('Ideal LPF')

subplot(2,4,6)
imshow(butter,[])
title('Butterworth LPF')

subplot(2,4,7)
imshow(gaussian,[])
title('Gaussian LPF')

subplot(2,4,8)
imshow(abs(img-gaussian),[])
title('Difference')


figure('Name','Filters','NumberTitle','off');

subplot(1,3,1)
imshow(H_ideal,[])
title('Ideal Filter')

subplot(1,3,2)
imshow(H_butter,[])
title('Butterworth Filter')

subplot(1,3,3)
imshow(H_gaussian,[])
title('Gaussian Filter')