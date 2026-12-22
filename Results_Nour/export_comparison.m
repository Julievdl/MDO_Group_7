function export_comparison
% Run in this folder. Uses only saved data and base MATLAB.
B=load('baseline_v3.mat'); R=load('results.mat'); V=load('validation.mat');
f=B.f_initial; g=f.g_0;
assert(V.info.converged && R.feasible && abs(V.Jcheck-R.fval)<1e-8)
names=["Upper A"+string((0:5)');"Lower A"+string((0:5)');"Root chord (m)";"Kink-tip taper";"Semispan (m)";"LE sweep (deg)";"Cruise Mach";"Altitude (m)"];
writetable(table(names,R.box.x0,R.x_opt,R.z_baseline,R.z_opt,'VariableNames',{'Variable','Run0','Optimised','Run0_norm','Optimised_norm'}),'variables.csv')
labels=["Objective CO2 kg";"Objective normalised";"MTOW residual kg";"Tank residual m3";"Loading residual N/m2";"MTOW norm";"Tank norm";"Loading norm";"Fuel kg";"MTOW kg";"Wing kg";"Fixed kg";"Fuel N";"MTOW N";"Wing N";"Fixed N";"Fuel m3";"Tank geometric m3";"Tank usable m3";"Cruise V m/s";"Altitude m";"Mach";"q Pa";"Re";"CT 1/s";"eta";"CL";"Alpha deg";"CD wing";"CDi wing";"L/D";"D AW N";"CD AW";"Area m2";"MAC m";"Loading N/m2";"AR";"Inboard LE deg";"Outboard LE deg";"Root chord m";"Kink chord m";"Tip chord m";"Inboard panel span m";"Outboard panel span m";"Full span m";"Cruise mass kg";"Cruise n";"Sizing n";"Sizing Mach";"Sizing V m/s";"Sizing Re";"Sizing q Pa"];
for k=1:2
    if k==1,d=B.d_initial;v=B.v_initial;tag='Run0';else,d=V.dcheck;v=R.v_opt;tag='Optimised';end
    A=load(sprintf('aero%d.mat',k));a=A.cruise;w=a.Wing;s=a.Section;t=A.critical.Wing;
    assert(abs(a.CLwing-d.C_L_des)<1e-5 && abs(a.CDwing-d.C_D_wing)<1e-6 && abs(A.critical.CLwing-d.C_L_nmax)<1e-4)
    n=sum(w.Yst<f.b_k); n2=numel(w.Yst)-n;
    dy=[repmat(f.b_k/n,n,1);repmat((v.s-f.b_k)/n2,n2,1)];
    assert(max(abs(cumsum(dy)-dy/2-w.Yst(:)))<0.001)
    a.CDiwing=2*sum(w.chord(:).*w.cdi(:).*dy)/d.S;
    disp([a.Alpha,a.CDiwing,a.CDwing])
    m=[d.m_f;d.m_TO;d.m_wing;f.m_fixed];
    c=[d.m_TO-f.m_TO_0;d.V_fuel-d.V_usable;d.W_S-f.W_S_0];
    cn=c./[f.m_TO_0;f.f_tank*f.V_tank_0;f.W_S_0];
    if k==2,assert(norm(cn-V.ccheck,inf)<1e-8),end
    X(:,k)=[d.m_CO2;d.m_CO2/B.CO2_initial;c;cn;m;m*g;d.V_fuel;d.V_tank;d.V_usable;d.V_cruise;v.h_cruise;v.M_cruise;d.q_cruise;d.Re_cruise;d.c_T;d.eta;d.C_L_des;a.Alpha;d.C_D_wing;a.CDiwing;d.E_LD;d.D_AW;d.D_AW/(d.q_cruise*d.S);d.S;d.MAC;d.W_S;d.AR;v.Lambda_LE;v.Lambda_LE;v.c_r;d.c_k;d.c_t;f.b_k;v.s-f.b_k;d.b;d.m_des;1;f.n_max;f.M_MO_ref;d.V_MO_ref;d.Re_MO;d.q_MO];
    y=[0 f.b_k v.s];ch=[v.c_r d.c_k d.c_t];
    cs=interp1(y,ch,s.Y(:),'linear','extrap');
    writeData([w.Yst(:),w.chord(:),w.ccl(:),w.chord(:).*w.cdi(:)],{'y_m','chord_m','cCl_m','cCdi_m'},[tag '_cruise.csv'])
    writeData([s.Y(:),cs,cs.*s.Cd(:)],{'y_m','chord_m','cCd_profile_wave_m'},[tag '_profile_wave.csv'])
    writeData([t.Yst(:),t.chord(:),t.ccl(:)],{'y_m','chord_m','cCl_m'},[tag '_critical.csv'])
    writeData([y(:),y(:)*tand(v.Lambda_LE),y(:)*tand(f.Gamma_dihedral),ch(:),[0;f.theta_k;f.theta_t]],{'y_m','xLE_m','zLE_m','chord_m','twist_deg'},[tag '_geometry.csv'])
    x=(1-cos(linspace(0,pi,1001)'))/2;
    [u,l]=D_airfoil2(v.A_u,v.A_l,x);
    writeData([x,u(:,2),l(:,2)],{'x_c','upper_z_c','lower_z_c'},[tag '_airfoil.csv'])
end
assert(all(isfinite(X),'all'))
writetable(table(labels,X(:,1),X(:,2),'VariableNames',{'Quantity','Run0','Optimised'}),'comparison.csv')
end
function writeData(x,n,file)
assert(all(isfinite(x),'all'))
writetable(array2table(x,'VariableNames',n),file)
end
