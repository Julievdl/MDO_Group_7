function check_viscous(r,log,msg,target,mach)
% Check the entire transcript as later warnings can replace lastwarn.
txt=regexprep(lower([log ' ' msg]),'\s+',' ');
issue=regexp(txt,'transonic analysis diverged|did not converge(?: in section\s*\d+)?','match');
if ~isempty(issue)
    error('Q3D:InvalidAerodynamics','M %.8f, CL %.9f, %s', ...
          mach,target,strjoin(unique(issue),', '));
end
if ~isstruct(r) || ~isscalar(r) || ~all(isfield(r,{'CLwing','CDwing','Section'})) ...
        || ~positive(r.CLwing) || ~positive(r.CDwing) || abs(r.CLwing-target)>1e-3
    error('Q3D:InvalidAerodynamics','Invalid wing output at M %.8f, CL %.9f.',mach,target)
end
s=r.Section;
for key={'Y','Cl','Cd','Cm'}
    name=key{1};
    if ~isstruct(s) || ~isscalar(s) || ~isfield(s,name) || ~isnumeric(s.(name)) ...
            || ~isvector(s.(name)) || ~isreal(s.(name)) || any(~isfinite(s.(name))) ...
            || numel(s.Y)<2 || numel(s.(name))~=numel(s.Y)
        error('Q3D:InvalidAerodynamics','Invalid sectional %s at M %.8f.',name,mach)
    end
end
end
function ok=positive(x)
ok=isnumeric(x) && isscalar(x) && isreal(x) && isfinite(x) && x>0;
end
