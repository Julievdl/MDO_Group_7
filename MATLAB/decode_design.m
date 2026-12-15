function [v,x] = decode_design(z,box)
% Convert the optimizer coordinates to physical inputs for evaluate_design.
validateattributes(z,{'numeric'},{'real','finite','vector','numel',18});
z = z(:);
assert(all(z>=-1e-12 & z<=1+1e-12),'Trial point outside normalized bounds.');
x = box.lo + box.width.*z;
v = box.v0;
v.A_u = x(1:6).';
v.A_l = x(7:12).';
v.c_r = x(13);
v.lambda_kt = x(14);
v.s = x(15);
v.Lambda_LE = x(16);
v.M_cruise = x(17);
v.h_cruise = x(18);
end
