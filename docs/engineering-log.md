# Engineering log

## [date you ran it] Reference model (answer key)
- Chose the motor from Dong et al. (2023), Table 1, and set up params.m.
- Wrote and ran foc_reference.m (plain MATLAB, ideal inverter) as an answer key.
- Result: start-up to 100 rad/s in 0.437 s, step 100 to 150 rad/s in 0.223 s, load dip of 0.93 rad/s, max |id| of 0.009 A.
- Noted that the paper's torque constant (0.593 N.m/A) disagrees with its own torque equation (1.5*p*Phi = 0.8325 N.m/A). Using 0.8325.

## 15-16 December 2026: Simscape power stage
- Built: DC source (440 V), three-phase converter, current sensor, PMSM, torque source, motion sensor, scope.
- PMSM set to the Dong et al. values (3 pole pairs, 0.185 Wb, 0.3 ohm, 8.5 mH, J = 0.0755, B = 0.001).
- Issue: the converter's G port would not accept a plain signal. It needs a Six-Pulse Gate Multiplexer, fed through a Simulink-PS Converter.
- Changed the converter's threshold voltage from 6 V to 0.5 V and added protection diodes.
- Result: ran for 0.05 s with all switches off and no load. Speed stayed at zero (about 1e-38 rad/s, rounding noise).
- Next: add the PWM generator and check the phase voltages.

- Scope autoscaled onto rounding noise (about 1e-38 rad/s), so I plotted the speed from the workspace instead (To Workspace block, then plot(out.tout, out.w)). Speed stays at zero with all switches off and no load, as expected. Figure: results/fig_power_stage_speed_zero.png.

- PWM stage verified. ModWave peak 0.136 = 30 V / 220 V (the block normalises by Vdc/2). Phase currents settle to about 11 A peak at 50 Hz, matching the hand estimate 30 V / |Z| with |Z| = sqrt(0.3^2 + (2*pi*50*8.5e-3)^2) = 2.7 ohm. Early asymmetry is the decaying DC offset (L/R about 28 ms). Rotor only wobbles (about +/-0.5 rad/s) because a fixed 50 Hz field cannot be followed from standstill. Gate pulses switch between 0 and 1 (zoom needed at 10 kHz).
