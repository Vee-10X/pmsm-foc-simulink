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


## [date]: dq command and id/iq measurement

**Built**
- Replaced the three test sine waves with a dq voltage command: Constant [0 10 0] (Vd = 0, Vq = 10 V) into Park to Clarke Angle Transform, then Inverse Clarke Transform, then the PWM Generator Vabc input.
- Electrical angle = p x rotor angle (motion sensor port A, through a PS-Simulink Converter, a Unit Delay of 1e-6 s and a Gain p). The same angle feeds the measurement path.
- Measurement path: current sensor, PS-Simulink Converter, Clarke Transform, Clarke to Park Angle Transform, then a scope of id and iq.

**Problems and fixes**
- ModWave was flat (a = +0.0455, b = c = -0.0227), so the 10 V was applied along the magnet axis and produced no torque. Cause: Alpha-axis alignment was set to Q-axis in the transform block, while the PMSM places the d-axis on phase a at zero angle. Fixed by setting it to D-axis.
- The measurement block also needed D-axis alignment. With Q-axis alignment the iq trace came out inverted (-24 A).
- Algebraic-loop warning (angle feedback through the PWM and the Simscape network). Fixed with a Unit Delay (1e-6 s) in the angle path. The warnings disappeared.

**Results (Vq = 10 V, no load, 0.8 s)**
- ModWave: sinusoids with a 0.045 peak (10 V / 220 V), frequency rising as the rotor accelerates, positive phase sequence.
- iq peaks at about +24 A near 0.057 s and falls to near 0 by about 0.3 s. This agrees with the torque implied by the speed curve (about 23 A). id returns to about 0 A, so there is no constant angle offset.
- Speed at 0.8 s is about 19.5 rad/s and still rising, against 17.9 rad/s in the plain-MATLAB reference model (final value 18.0 = Vq / (p x Phi)).
- PMSM block settings checked against Dong et al. Table 1: all match.

**Differences from the reference model (open)**
- Early id dip (-8.7 A) and a higher iq peak (24 A against about 19 A).
- Speed rises about 6 ms later than the reference at first, then ends higher.
- Possible causes: inverter voltage errors at 2% modulation (10 V of 440 V), or a lag in the angle or current measurement. To check: Solver Configuration local-solver sample time and Unit Delay settings. The closed-loop test should show whether it matters.

**Next:** current controllers (two PI loops with Kp_c = 26.7 and Ki_c = 942.5), starting with an iq step of 5 A.
