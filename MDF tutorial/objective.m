function [f] = objective(x)
    % x expected as x = [z1, z2, x1]
    z1 = x(1);
    z2 = x(2);
    x1 = x(3);
    disp('obj eval')
    mda(x)
    %y1 and y2 from global
    global data;
    y1 = data.y1;
    y2 = data.y2;

    f = x1^2 + z2 + y1 + exp(-y2);
end