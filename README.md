# Modelling and Simulation of Field-Oriented Control of a Permanent Magnet Synchronous Motor with a Three-Phase Inverter in MATLAB/Simulink

Status: In progress

## Overview
This project models a permanent magnet synchronous motor (PMSM) drive in MATLAB/Simulink. The model includes a DC source, a three-phase inverter with PWM switching, the PMSM and its sensors, and is controlled with field-oriented control (FOC). The drive is evaluated on torque response, speed tracking and load-disturbance rejection. A simpler dq-frame model is used to design the controller gains and to cross-check the full model.

## Aim
To model a PMSM drive supplied through a three-phase inverter and control it with field-oriented control, so that its torque response, speed tracking and load-disturbance rejection can be evaluated.

## Objectives
- Model the power stage: a DC source, a three-phase two-level inverter and a PMSM in Simulink/Simscape Electrical.
- Implement PWM switching for the inverter and verify the gate signals and phase voltages.
- Add sensing: phase currents, rotor speed and rotor angle, with Clarke and Park transformations to obtain id and iq.
- Implement field-oriented control with decoupling, d- and q-axis PI current loops (id* = 0, which sets the torque) and an outer PI speed loop.
- Evaluate torque control: response of the torque to a step in the current command.
- Evaluate speed regulation: tracking of speed references, and rejection of a load-torque disturbance (speed dip and recovery).
- Cross-check the results against a simple dq-frame reference model and a published simulation, and explain the differences.
- Document assumptions, limitations and results, with all figures reproducible from the repository.

## Motor and supply
The motor parameters are those of Table 1 in Dong et al. (2023): 3.9 kW, 3000 rpm, 12.5 N.m, 3 pole pairs, flux 0.185 Wb, Rs = 0.3 ohm, Ld = Lq = 8.5 mH, J = 0.0755 kg.m2, B = 0.001 N.m.s. The DC link is 440 V. The controller gains and test scenario are my own design.

## Scope and limitations
- Included: switching inverter, PWM, PMSM, current and speed sensors, FOC with three PI loops.
- Assumed: constant DC supply (no battery model), ideal sensors, linear motor magnetics, no thermal effects.
- Not modelled: vehicle dynamics, tyre-road adhesion, wheel-slip (traction) control, battery, efficiency and losses.

## Repository structure
- `scripts/`: parameters (`params.m`) and the dq-frame reference simulation (`foc_reference.m`)
- `model/`: Simulink/Simscape model files (to be added)
- `results/`: figures and tables
- `docs/`: project brief and notes

## Results
To be completed. Only results produced by the model will be shown here.

## References
- Dong, C. S. T., Le, H. H., Vo, H. H. (2023). Field oriented controlled permanent magnet synchronous motor drive for an electric vehicle. International Journal of Power Electronics and Drive Systems, 14(3), 1374-1381. DOI: 10.11591/ijpeds.v14.i3.pp1374-1381. Licensed CC BY-SA 4.0.
