function [img_bits,a1,a2,a3]=image2bits(filename)
img_mat = imread(filename);

% [A,map,transparency] = imread(filename);
[a1,a2,a3]=size(img_mat);
img_vec=img_mat(:);
img_bits_mat=de2bi(img_vec);
img_bits=img_bits_mat(:);
end