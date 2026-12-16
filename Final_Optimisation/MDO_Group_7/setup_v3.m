function [B,z0,lb,ub,box,z_baseline]=setup_v3(variant,cap)
assert(variant==0 && cap==.802)
if ~isfolder('Storage'), mkdir('Storage'); end
addpath(fullfile(pwd,'matlab-jsystem-master','src'),'-begin')
for name={'Q3D_solver.p','EMWET.p','D_airfoil2.m'}
    assert(strcmpi(which(name{1}),fullfile(pwd,name{1})),'Missing or shadowed %s',name{1})
end
assert(strcmpi(which('jsystem'),fullfile(pwd,'matlab-jsystem-master','src','jsystem.m')))
for name={'avl.exe','vgk.exe','vgkcon.exe','xfoil.exe'}
    assert(isfile(fullfile(pwd,'Storage',name{1})),'Missing solver file %s',name{1})
end
B=load('baseline_v3.mat');
[z_baseline,lb,ub,box]=design_space(B.v_initial,B.f_initial);
assert(isscalar(cap) && cap>=B.v_initial.M_cruise && cap<=B.f_initial.M_MO_ref)
% Preserve the original coordinate map and the structural operating point.
ub(17)=(cap-box.lo(17))/box.width(17);
z0=z_baseline;
assert(all(z0>=lb & z0<=ub))
end
