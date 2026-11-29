function [] = mda(x)
    % x expected as x = [z1, z2, x1]
    global data;

    if isequal(x, data.xlast), return; end
    disp('mda start')
    %y1 and y2 from global
    

    for i = 1:100
        disp(i)
        y1_new = discipline1(x);
        y2_new = discipline2(x);
        
        if isnan(y2_new)
            data.y1 = NaN;  
            data.y2 = data.y2_init;   % store the initial guess in data.y2_init
            break
        end
        
        max_error = max(abs(y1_new - data.y1), abs(y2_new - data.y2));
        if max_error < data.tol
            data.y2 = y2_new;
            data.y1 = y1_new;
            break
        end
        data.y2 = y2_new;
        data.y1 = y1_new;

        disp('mda done')
        data.xlast = x;
    end