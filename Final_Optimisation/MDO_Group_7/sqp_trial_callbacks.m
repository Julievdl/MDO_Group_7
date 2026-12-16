function [objective,nonlcon]=sqp_trial_callbacks(obj,con,start)
% Only wrap the public SQP line-search callbacks, never the MDA or FD calls.
objective=@value;
nonlcon=@limits;
pending=[]; partner='';
    function paired=consume(z,kind)
        paired=isequal(z(:),pending) && strcmp(partner,kind);
        pending=[]; partner='';
    end
    function reject(ME,z,next)
        if isequal(z(:),start(:)) || ~any(strcmp(ME.identifier, ...
                {'Q3D:InvalidAerodynamics','MDA:NoConvergence'}))
            rethrow(ME)
        end
        % Share rejection with the immediately paired value callback only.
        pending=z(:); partner=next;
        fprintf('SQP rejected trial (%s). %s\n',ME.identifier,ME.message)
    end
    function [J,g]=value(z)
        paired=consume(z,'objective');
        if nargout>1
            [J,g]=obj(z);
        elseif paired
            J=NaN;
        else
            try
                J=obj(z);
            catch ME
                reject(ME,z,'constraints')
                J=NaN;
            end
        end
    end
    function [c,e,G,E]=limits(z)
        paired=consume(z,'constraints');
        if nargout>2
            [c,e,G,E]=con(z);
        elseif paired
            c=nan(3,1); e=[];
        else
            try
                [c,e]=con(z);
            catch ME
                reject(ME,z,'objective')
                c=nan(3,1); e=[];
            end
        end
    end
end
