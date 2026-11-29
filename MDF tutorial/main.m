global data;

y2_initguess = 0;
tolerance = 1e-8;

data.y1_init = 1;
data.y2_init = y2_initguess;

data.y1 = 1;
data.y2 = y2_initguess;
data.tol = tolerance;

z1_guess = 5;
z2_guess = 2;
x1_guess = 1;

%Design vector
x = [z1_guess, z2_guess, x1_guess];

lower_bounds = [-10, 0, 0];
upper_bounds = [10, 10, 10];

data.xlast = [];
[xopt, fopt, outputflag] = fmincon(@objective,x,[],[],[],[],lower_bounds,upper_bounds,@constraints);

disp(xopt)
disp(data.y1)
disp(data.y2)
disp(fopt)
disp(outputflag)