function [y1] = discipline1(x)
    % x expected as x = [z1, z2, x1]
    z1 = x(1);
    z2 = x(2);
    x1 = x(3);
    
    %y1 and y2 from global
    global data;
    y2 = data.y2;
    
    %replace y1 with calculated 
    y1 = z1^2 + x1 + z2 - 0.2*y2;
end