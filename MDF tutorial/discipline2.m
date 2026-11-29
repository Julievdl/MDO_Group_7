function [y2] = discipline2(x)
    % x expected as x = [z1, z2, x1]
    z1 = x(1);
    z2 = x(2);
    x1 = x(3);

    %y1 and y2 from global
    global data;
    y1 = data.y1;
    
    %replace y2 with calculated
    if y1 < 0, y2 = NaN; return; end
    y2 = sqrt(y1) + z1 + z2;
end