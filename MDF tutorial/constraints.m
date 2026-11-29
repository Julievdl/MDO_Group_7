function [c, ceq] = constraints(x)
    % x expected as x = [z1, z2, x1]
    z1 = x(1);
    z2 = x(2);
    x1 = x(3);
    
    mda(x);
    
    %y1 and y2 from global
    global data;
    y1 = data.y1;
    y2 = data.y2;
    
    ineq1 = -(y1/3.16) + 1;
    ineq2 = -1 + (y2/24);

    c = [ineq1, ineq2];
    ceq = [];
end