function run_full_optimisation
% Launch the full Run 0 case from this folder.
root=fileparts(mfilename('fullpath'));
previous=pwd;
cleanup=onCleanup(@() cd(previous));
cd(root)
run_v3(0,0.802,false)
end
