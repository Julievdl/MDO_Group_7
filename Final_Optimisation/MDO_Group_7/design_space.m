function [z0,lb,ub,box] = design_space(v0,f)
% Call once with the verified initial design. Keep box fixed during SQP.
u = v0.A_u(:);
l = v0.A_l(:);
assert(numel(u)==6 && numel(l)==6,'Expected six coefficients per surface.');
a = [u;l];
% Proposed relative half-widths. The final pair has a small thickness gap.
p = [0.10*ones(5,1);0.03];
delta = [p;p].*abs(a);
box.v0 = v0;
box.x0 = [a;v0.c_r;v0.lambda_kt;v0.s;v0.Lambda_LE;v0.M_cruise;v0.h_cruise];
box.lo = [a-delta;0.9*v0.c_r;0.20;0.9*v0.s;30;0.9*f.M_cruise_ref;0.9*f.h_cruise_ref];
box.hi = [a+delta;1.1*v0.c_r;0.50;1.1*v0.s;40;f.M_MO_ref;1.1*f.h_cruise_ref];
box.width = box.hi-box.lo;
assert(all(isfinite([box.x0;box.lo;box.hi])) && all(box.width>0),'Invalid bounds.');
% Sufficient for positive interior thickness with the shared CST basis and zero TE gap.
assert(all(box.lo(1:6)>box.hi(7:12)),'CST bounds permit inverted coefficient pairs.');
ck_min = box.lo(13)-f.b_k*(tand(box.hi(16))-tand(f.Lambda_TE_k));
assert(ck_min>0 && box.lo(14)>0 && box.lo(15)*f.eta_tank_end>f.b_k,'Invalid planform bounds.');
z0 = (box.x0-box.lo)./box.width;
lb = zeros(18,1);
ub = ones(18,1);
assert(all(z0>=lb & z0<=ub),'Initial design outside bounds.');
end
