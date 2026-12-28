function img_mat=bits2image(img_bits,a1,a2,a3)
img_bits=uint8(img_bits);
if length(img_bits)~=a1*a2*a3*8
    fprintf("The size of bitstream does not match the size of image!\n");
else    
    len=length(img_bits);
    img_bits_mat=reshape(img_bits,len/8,8);
    img_bytes=bi2de(img_bits_mat);
    img_mat =reshape(img_bytes,a1,a2,a3);
    imshow(img_mat);
end
end