% params.m
% Motor, supply, controller and test-scenario parameters for the PMSM drive project.
%
% Motor data: Table 1 of C. S. T. Dong, H. H. Le, H. H. Vo, "Field oriented controlled
% permanent magnet synchronous motor drive for an electric vehicle", Int. J. Power
% Electronics and Drive Systems, 14(3), 1374-1381, 2023 (open access, CC BY-SA 4.0).
% Controller gains and the test scenario are my own design (see docs/gain-derivation.md).

%% Motor (Dong et al., Table 1)
PN  = 3900;       % rated power (W)
nN  = 3000;       % rated speed (rpm)
TN  = 12.5;       % rated torque (N.m)
IN  = 14.9;       % rated current (A)
p   = 3;          % pole pairs
Phi = 0.185;      % permanent-magnet flux linkage (Wb)
Rs  = 0.3;        % stator resistance (ohm)
Ld  = 8.5e-3;     % d-axis inductance (H)
Lq  = 8.5e-3;     % q-axis inductance (H)
J   = 0.0755;     % motor inertia (kg.m^2)
B   = 0.001;      % rotational damping (N.m.s)
Kt  = 1.5*p*Phi;  % torque per amp of iq (N.m/A), from Te = 1.5*p*Phi*iq

%% Supply and switching
Vdc = 440;        % DC-link voltage (V), as in Dong et al.
fsw = 10e3;       % PWM switching frequency (Hz), my choice

%% Limits
iq_max = 21.1;    % current limit (A), as in Dong et al.
v_max  = 255;     % voltage limit per axis (V), about Vdc/sqrt(3)

%% Current-loop PI gains (zero-pole cancellation)
kf  = 0.05;                   % bandwidth as a fraction of fsw (0.05 to 0.2 in the paper)
wc  = 2*pi*kf*fsw;            % current-loop bandwidth (rad/s)
Kp_c = wc*Ld;                 % proportional gain (V/A)
Ki_c = wc*Rs;                 % integral gain (V/(A.s))

%% Speed-loop PI gains (desired overshoot and settling time)
Mp    = 0.05;                 % desired overshoot (fraction)
tset  = 0.1;                  % desired settling time (s)
zeta  = sqrt(log(Mp)^2/(pi^2 + log(Mp)^2));
wn    = -log(0.01)/(zeta*tset);
Kp_s  = (2*zeta*wn*J - B)/Kt; % proportional gain (A per rad/s)
Ti_s  = Kt*Kp_s/(J*wn^2);     % integral time (s)
Ki_s  = Kp_s/Ti_s;            % integral gain

%% Test scenario
w1 = 100;         % first speed reference (rad/s), applied at t = 0
w2 = 150;         % second speed reference (rad/s)
t_step2 = 0.8;    % time of the speed step (s)
TL_load = 10;     % load torque (N.m)
t_load  = 1.5;    % time the load is applied (s)
T_end   = 2.0;    % stop time (s)
