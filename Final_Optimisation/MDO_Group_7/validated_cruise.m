function r=validated_cruise(v,d,f)
target=d.m_des*f.g_0/(d.q_cruise*d.S);
lastwarn('','');
log=evalc('r=Q3D_runner(1,v,d,f);');
msg=lastwarn;
try
    check_viscous(r,log,msg,target,v.M_cruise)
catch ME
    save([tempname(pwd) '_q3d_failure.mat'],'v','d','f','target','log','msg','r')
    rethrow(ME)
end
if ~isempty(msg) || contains(lower(log),'warning:')
    fprintf('%s\n',log)
end
end
