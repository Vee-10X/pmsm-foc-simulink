% foc_reference.m
% Reference simulation of a PMSM with field-oriented control (FOC), written in plain MATLAB.
% Purpose: an "answer key" used to cross-check the Simulink/Simscape model.
% It uses the dq-frame equations with an ideal (averaged) inverter, so it has no switching ripple.
%
% HOW TO RUN: keep params.m and this file in the same folder, open MATLAB in that folder,
% type   foc_reference   in the Command Window and press Enter.

clear; clc; close all;
params;                       % loads motor, gains and test scenario

%% Simulation settings
dt = 1e-5;  N = round(T_end/dt);  stride = 10;

%% Motor equations: x = [id; iq; wm]
f = @(x,Vd,Vq,TL) [ ...
    (Vd - Rs*x(1) + p*x(3)*Lq*x(2)) / Ld; ...
    (Vq - Rs*x(2) - p*x(3)*Ld*x(1) - p*x(3)*Phi) / Lq; ...
    (1.5*p*(Phi*x(2) + (Ld-Lq)*x(1)*x(2)) - TL - B*x(3)) / J ];

%% Run
x = [0; 0; 0];
ei = 0; eid = 0; eiq = 0;                 % integrator states of the three PIs
nlog = floor((N-1)/stride) + 1;
L = zeros(nlog, 7);                       % t, wref, wm, id, iq, Te, TL
row = 0;

for k = 1:N
    t = (k-1)*dt;
    if t < t_step2, wref = w1; else wref = w2; end
    if t < t_load,  TL = 0;    else TL = TL_load; end

    % speed PI -> iq reference (clamp + anti-windup)
    e = wref - x(3);
    u = Kp_s*e + Ki_s*ei;
    iq_ref = min(max(u, -iq_max), iq_max);
    if abs(u) < iq_max, ei = ei + e*dt; end

    % current PIs
    e_d = 0 - x(1);
    e_q = iq_ref - x(2);
    ud = Kp_c*e_d + Ki_c*eid;
    uq = Kp_c*e_q + Ki_c*eiq;

    % decoupling
    we = p*x(3);
    Vd = ud - we*Lq*x(2);
    Vq = uq + we*(Ld*x(1) + Phi);

    % voltage limit with anti-windup
    if abs(Vd) < v_max, eid = eid + e_d*dt; end
    if abs(Vq) < v_max, eiq = eiq + e_q*dt; end
    Vd = min(max(Vd, -v_max), v_max);
    Vq = min(max(Vq, -v_max), v_max);

    % motor update (Runge-Kutta 4)
    k1 = f(x,           Vd, Vq, TL);
    k2 = f(x + dt/2*k1, Vd, Vq, TL);
    k3 = f(x + dt/2*k2, Vd, Vq, TL);
    k4 = f(x + dt*k3,   Vd, Vq, TL);
    x  = x + dt/6*(k1 + 2*k2 + 2*k3 + k4);

    if mod(k-1, stride) == 0
        row = row + 1;
        Te = 1.5*p*(Phi*x(2) + (Ld-Lq)*x(1)*x(2));
        L(row,:) = [t, wref, x(3), x(1), x(2), Te, TL];
    end
end
L = L(1:row,:);
t = L(:,1); wref = L(:,2); w = L(:,3); id = L(:,4); iq = L(:,5); Te = L(:,6); TL = L(:,7);

%% Metrics
% 1) start-up to w1
sel = t < t_step2;
i1 = find(w(sel) >= w1, 1);
t_reach1 = t(i1);
os1 = max(w(sel)) - w1;
% 2) speed step w1 -> w2
sel = t >= t_step2 & t < t_load;
tt = t(sel); ww = w(sel);
i2 = find(ww >= w2, 1);
t_reach2 = tt(i2) - t_step2;
os2 = max(ww) - w2;
% 3) load step
sel = t >= t_load;
tl = t(sel) - t_load; wl = w(sel);
dip = w2 - min(wl);
band = 0.005*w2;                              % 0.5 percent band
kk = find(abs(wl - w2) > band, 1, 'last');
if isempty(kk), recover = 0; else recover = tl(min(kk+1, numel(tl))); end

fprintf('\n--- Metrics (your own Simulink model should give similar values) ---\n');
fprintf('Start-up to %g rad/s: reached after %.3f s, overshoot %.2f rad/s\n', w1, t_reach1, os1);
fprintf('Step %g -> %g rad/s:   reached after %.3f s, overshoot %.2f rad/s\n', w1, w2, t_reach2, os2);
fprintf('Load step %g N.m at %.1f s: speed dip %.2f rad/s, back within 0.5%% after %.0f ms\n', ...
        TL_load, t_load, dip, recover*1e3);
fprintf('Max |id| = %.4f A,  iq before load = %.2f A,  after load = %.2f A (expected about %.2f)\n', ...
        max(abs(id)), iq(find(t>=t_load-0.05,1)), iq(end), TL_load/Kt);

%% Plots
if ~exist('results','dir'), mkdir('results'); end
fig = figure('Position',[100 100 900 800]);
subplot(3,1,1); plot(t, wref, 'r--', t, w, 'b'); grid on;
ylabel('Speed (rad/s)'); legend('Reference','Actual','Location','southeast');
title('FOC of a PMSM: speed tracking and load step');
subplot(3,1,2); plot(t, id, t, iq); grid on;
ylabel('Current (A)'); legend('id','iq');
subplot(3,1,3); plot(t, Te, 'b', t, TL, 'r--'); grid on;
ylabel('Torque (N.m)'); xlabel('Time (s)'); legend('Te','Load torque');
try
    exportgraphics(fig, 'results/fig_reference_run.png');
catch
    saveas(fig, 'results/fig_reference_run.png');
end
disp('Saved results/fig_reference_run.png');
