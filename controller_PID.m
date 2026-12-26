function PIDresults = controller_PID(u,PIDparams)

    ref    = u(1);
    y      = u(2);
    y_old  = u(3);
    Ie_old = u(4);


    kp = PIDparams.kp;
    ki = PIDparams.ki;
    kd = PIDparams.kd;
    Ts = PIDparams.Ts;

    % Proportional Action
    P = kp*(ref-y);
    
    % Derivative Action
    dy = (y-y_old)/Ts;
    D  = -kd*dy;      

    % Integral Action
    I = ki*Ie_old;
    % Integral of the error
    Ie = Ie_old + (ref-y)*Ts;
   
    % Total Control Action
    u = P  + I + D;
    
    % Outpu of the function   
    PIDresults = [u, Ie, y, P, I, D]';


end