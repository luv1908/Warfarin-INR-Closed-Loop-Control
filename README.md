# Closed-Loop Warfarin Dosing: PID and Model Predictive Control of INR

Design and comparison of closed-loop controllers (discrete PID, MPC, MPC with integral action and dose constraints) that automatically adjust warfarin dosing to bring a patient's INR to a target value of 2.5. Developed in MATLAB/Simulink and tested *in silico* on a nonlinear patient model and on a population of 100 virtual patients.

> **Disclaimer.** This is an academic simulation study on virtual patients. It is not a medical device, it has not been clinically validated, and it must not be used to guide real therapy.

*Course project for Control of Biological Systems, University of Padova, A.Y. 2025–2026.*
*Authors: Lucilla Vianello, Alessia Montagnese.*

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Biomedical Engineering Background](#biomedical-engineering-background)
3. [Objectives](#objectives)
4. [Methodology](#methodology)
5. [System Architecture](#system-architecture)
6. [Technologies](#technologies)
7. [Repository Structure](#repository-structure)
8. [Installation and How to Run](#installation-and-how-to-run)
9. [Results and Performance Evaluation](#results-and-performance-evaluation)
10. [Limitations and Future Developments](#limitations-and-future-developments)
11. [Course-Provided Material and Data](#course-provided-material-and-data)
12. [References](#references)
13. [License](#license)

---

## Project Overview

The project implements and compares three closed-loop strategies for warfarin dosing:

1. a **discrete-time PID** controller acting on ln(INR);
2. a **condensed-form MPC** designed on a linearized patient model;
3. an **MPC with integral action** (velocity-form augmentation), first unconstrained and then with a non-negativity constraint on the dose, u(k) ≥ 0.

All controllers are implemented in Simulink with a consistent architecture (Interpreted MATLAB Function blocks with Unit Delay blocks for state storage), which makes the strategies directly comparable. Each controller is evaluated on a single patient (patient #001) and then on a population of 100 virtual patients with different parameters.

## Biomedical Engineering Background

Warfarin is a widely used anticoagulant that prevents the formation and propagation of harmful blood clots. An insufficient dose may fail to prevent clots, while an excessive dose increases the risk of bleeding and hemorrhage. Dose selection is difficult because patient sensitivity varies considerably and depends on diet, physical activity, concomitant medications and comorbidities.

Therapy is monitored through the **International Normalized Ratio (INR)**, a standardized measure of blood clotting time. Healthy individuals typically show INR values between 0.8 and 1.3, while patients under warfarin therapy generally require an INR between **2.0 and 3.0**.

## Objectives

- Design closed-loop algorithms that maintain the INR at the target value of **2.5**. The reference steps from INR = 1 to 2.5 at t = 48 h, and the patient is simulated with a nonlinear PK-PD model.
- Bring the INR into the therapeutic range [2, 3] within **168 h (5 days)** from the reference change.
- Compare PID and MPC strategies in terms of tracking, constraint handling and robustness to inter-patient variability.
- Assess how a fixed controller designed on a nominal model behaves on a heterogeneous population.

## Methodology

### Task 1 – Discrete PID

- Implemented in Simulink through an Interpreted MATLAB Function. Reference and measured INR are converted to ln(INR).
- Inputs: reference, current measurement, previous measurement and previous integral of the error (stored with two Unit Delay blocks). Outputs: total control action, updated integral, current measurement and the P, I, D contributions.
- The control action passes through a Zero-Order Hold and a saturation block enforcing the admissible dose limits (0 ≤ u(k) ≤ 50 mg), and is then applied to the nonlinear patient model.
- Gains tuned manually by trial and error: **Kp = 7 [1/mg]**, **Ki = 0.05 [1/(mg·h)]**, **Kd = 0**. Values of Kp below 4 did not bring the INR into the therapeutic band within 168 h, while values above 15 produced increasingly visible overshoot. A non-zero derivative term (e.g. Kd = 100 [h/mg]) gave no significant improvement, so a PI controller was kept.

### Task 2 – Linearized patient model

- Discrete-time first-order model with A = 0.84, B = 0.05, C = 1, implemented in Simulink with an Interpreted MATLAB Function and a Unit Delay block.
- The linear and nonlinear models were driven by the same open-loop profile (0 mg for the first 2 days, then 4 mg) and their ln(INR) outputs were compared on patient #001 and on the population.
- The state coincides with the output, so the measured ln(INR) is used directly as the controller state, with no observer.

### Task 3 – MPC on the linear model

- Condensed-form MPC using the prediction model of Task 2, with the QP matrices built by the course-provided functions (see [Course-Provided Material and Data](#course-provided-material-and-data)).
- Tuning: prediction horizon N = 30, Q = 10, R = 0.001. The long horizon compensates for the slow pole of the linear model (a = 0.84) and the small R/Q ratio allows aggressive tracking.
- Because the cost penalizes deviations of u from u_ref = 0, the steady-state dose that sustains INR = 2.5, u_ss = (1 − a)·y_ref / b ≈ 2.93 mg, is slightly penalized, which produces a small residual offset.

### Task 4 – MPC with integral action

- **Velocity-form augmentation.** The state is extended to x_a(k) = [x(k); u(k−1)] with Δu(k) = u(k) − u(k−1):

  x_a(k+1) = [[a, b], [0, 1]] x_a(k) + [b; 1] Δu(k),  y(k) = [1, 0] x_a(k)

  The decision variable is Δu, so the cost penalizes deviations from Δu_ref = 0, which removes the source of the offset found in Task 3. Prediction horizon PH = 20, Q = 10, R = 0.001.
- **Dose constraint u(k) ≥ 0.** Obtained without modifying the course function: it is called twice on the same augmented model, once with C = [1, 0] for the tracking cost and once with C = [0, 1], whose condensed prediction yields the future dose sequence used to build the inequality constraint. The QP is solved with `quadprog`.

## System Architecture

```
reference ──► ln(·) ──►  Controller (PID / MPC)  ──► Zero-Order Hold ──► Saturation ──► Patient model
                              ▲                                                      (nonlinear or linear)
                              │                                                              │
                         Unit Delay (state / previous error)                                 │
                              ▲                                                              │
                              └──────────────────────── ln(INR) measurement ◄───────────────┘
```

## Technologies

- MATLAB and Simulink (Interpreted MATLAB Function, Unit Delay, Zero-Order Hold and Saturation blocks)
- `quadprog` for the constrained MPC problem

## Repository Structure

```
.
├── controller_PID.m        # Discrete PID (P, I, D contributions and integral update)
├── main_task_1_1.m         # Task 1.1 – PID on patient #001
├── main_task_1_2.m         # Task 1.2 – PID on the 100-patient population
├── main_task_2.m           # Task 2 – linear vs nonlinear model (patient #001 / population)
├── main_task_3_1.m         # Task 3.1 – MPC on the linear plant
├── main_task_3_2.m         # Task 3.2 – MPC on nonlinear patient #001
├── main_task_3_3.m         # Task 3.3 – MPC on the population
├── main_task_4_1.m         # Task 4.1 – MPC with integral action, no constraints
├── main_task_4_2.m         # Task 4.2 – MPC with integral action and u(k) >= 0
├── simulink_scheme1.slx    # Closed-loop scheme with PID (Task 1)
├── simulink_scheme2.slx    # Linear vs nonlinear model (Task 2)
├── simulink_scheme3_1.slx  # MPC on the linear plant (Task 3.1)
├── simulink_scheme3_2.slx  # MPC on the nonlinear patient (Tasks 3.2, 3.3)
├── simulink_scheme4_1.slx  # MPC with integral action (Task 4.1)
├── simulink_scheme4_2.slx  # MPC with integral action and constraint (Task 4.2)
├── docs/
│   └── figures/            # Figures used in this README
├── LICENSE
└── README.md
```

## Installation and How to Run

Requirements: MATLAB with Simulink and the Optimization Toolbox (for `quadprog`).

The scripts load the virtual patients and the simulation parameters through functions of the course material (see below), which are **not distributed in this repository**. For this reason the code is provided for reading and for reference, and cannot be run out of the box without that material. With the course material available in a `Sources/` folder:

Each `main_task_*.m` script sets the controller parameters, runs the corresponding Simulink scheme and produces the figures:

```matlab
main_task_1_1   % PID on patient #001
main_task_1_2   % PID on the 100-patient population
main_task_2     % linear vs nonlinear model; set sub_task = 1 (patient #001) or 2 (population)
main_task_3_1   % MPC on the linear plant
main_task_3_2   % MPC on nonlinear patient #001
main_task_3_3   % MPC on the population (prints the number of patients outside the band)
main_task_4_1   % MPC with integral action, no constraints
main_task_4_2   % MPC with integral action and u(k) >= 0 (prints the number of patients outside the band)
```

`main_task_3_3.m` and `main_task_4_2.m` compute and print the number of patients whose INR leaves the [2, 3] band for t ≥ 168 h, which is the figure reported in the results below.

## Results and Performance Evaluation

All results are obtained in simulation on virtual patients. The reference is INR = 2.5, the therapeutic range is [2, 3], and the "outside the band" counts refer to t ≥ 168 h.

### PID (Task 1)

On patient #001 the INR enters the therapeutic range within 168 h (INR = 2.32 at t = 168 h) and converges asymptotically to 2.5. The dose first increases to compensate for the low INR and then converges to a nearly constant maintenance dose. On the population, the INR of the majority of patients reaches the [2, 3] range within 5 days, and the standard deviation is larger during the transient and decreases at steady state. Inter-patient variability in the required doses is considerable.

![PID control, patient #001](docs/figures/task1_pid_patient001.png)
*Figure 1. INR response and warfarin dose for virtual patient #001 under PID control.*

![PID control, 100 virtual patients](docs/figures/task1_pid_population.png)
*Figure 2. INR response and warfarin dose of 100 virtual patients (left), mean ± 1 std (right).*

### Linear vs. nonlinear model (Task 2)

For patient #001, at t = 480 h the linear model reaches ln(INR) = 1.20 against 1.05 for the nonlinear model: the linear model overestimates the response, since the nonlinear pharmacodynamics cannot be fully captured by a first-order approximation. On the population, the variability reflects the inter-patient variability of the nonlinear model parameters. A fixed linear model calibrated on population-average dynamics cannot represent individual and population behavior with the same accuracy.

![Linear vs nonlinear model](docs/figures/task2_linear_vs_nonlinear.png)
*Figure 3. ln(INR) of the linear and nonlinear models under the same open-loop dose profile: patient #001 (left), population (center), mean ± 1 std (right).*

### MPC (Task 3)

- **Linear plant (Task 3.1):** INR enters the therapeutic range within 72 h and converges to 2.498. The residual offset is explained by u_ref = 0 in the cost.
- **Nonlinear patient #001 (Task 3.2), no retuning:** INR enters the band by 96 h and stays in it, with an overshoot to 2.82 around t = 144–168 h before settling near 2.47. A persistent offset of about 0.03 INR remains, since the internal model overestimates the drug effect at higher doses.
- **Population (Task 3.3), no retuning:** the mean INR converges to the reference with decreasing standard deviation; **11 out of 100 patients** are outside the band at t ≥ 168 h.

![MPC on the linear plant](docs/figures/task3_mpc_linear_plant.png)
*Figure 4. MPC on the linear plant (Task 3.1): INR (left) and warfarin dose (right).*

![MPC on nonlinear patient #001](docs/figures/task3_mpc_patient001.png)
*Figure 5. MPC applied to the nonlinear model of virtual patient #001: INR (left) and warfarin dose (right).*

![MPC, 100 virtual patients](docs/figures/task3_mpc_population.png)
*Figure 6. MPC on 100 virtual patients: INR and warfarin dose (left), mean ± 1 std (right).*

### MPC with integral action (Task 4)

- **Unconstrained (Task 4.1):** on patient #001 the INR enters the band by 120 h with an overshoot to 2.82 around 144–168 h and settles around 2.47, which reduces but does not fully remove the offset. On the population the steady-state tracking improves, but negative doses appear for several patients during the transient, a nonphysiological artifact of the unconstrained optimization.
- **With u(k) ≥ 0 (Task 4.2):** on patient #001 the tracking is the same as the unconstrained controller, and the minimum dose over all patients and time steps is exactly 0 mg, so the constraint is active and enforced. **14 out of 100 patients** are outside the band at t ≥ 168 h.

![MPC with integral action, patient #001](docs/figures/task4_mpc_integral_patient001.png)
*Figure 7. MPC with integral action and no constraints, virtual patient #001: INR (left) and warfarin dose (right).*

![MPC with integral action, 100 virtual patients](docs/figures/task4_mpc_integral_population.png)
*Figure 8. MPC with integral action and no constraints on 100 virtual patients: INR and warfarin dose (left), mean ± 1 std (right). Negative doses appear during the transient.*

![MPC with integral action and constraint, patient #001](docs/figures/task4_mpc_integral_constrained_patient001.png)
*Figure 9. MPC with integral action and u(k) ≥ 0, virtual patient #001: INR (left) and warfarin dose (right).*

![MPC with integral action and constraint, 100 virtual patients](docs/figures/task4_mpc_integral_constrained_population.png)
*Figure 10. MPC with integral action and u(k) ≥ 0 on 100 virtual patients: INR and warfarin dose (left), mean ± 1 std (right).*

### Comparison of the controllers

| Controller | Patient #001: INR in [2, 3] | Steady-state tracking | Dose constraints | Limitations |
|---|---|---|---|---|
| PID | within 168 h | Converges towards 2.5 | 0 ≤ u(k) ≤ 50 mg | Fixed gains do not account for inter-patient variability |
| MPC | within 96 h | Small residual offset | 0 ≤ u(k) ≤ 50 mg | Linear model mismatch; 11/100 outside the range at t ≥ 168 h |
| MPC + integral action | within 120 h | Offset reduced | None | Negative doses observed during the transient |
| MPC + integral action + constraint | Similar to unconstrained MPC | Offset reduced, non-negative dosing | u(k) ≥ 0 | 14/100 outside the range at t ≥ 168 h |

The benefits of the MPC over the PID are explicit constraint handling, smoother control action and anticipatory behavior; however it does not remove the population-level limitation. The violations increase from 11/100 (Task 3.3) to 14/100 (Task 4.2) despite better tracking on patient #001. A possible explanation is that integral action causes greater overshoot in patients who are more sensitive to warfarin; this hypothesis has not been verified.

## Limitations and Future Developments

- **Population-level limitation.** In all four controllers a small but persistent fraction of the population falls outside the therapeutic band. This is a consequence of controlling a heterogeneous population with a nominal patient model, not an artifact.
- **Model mismatch.** The residual offset is a structural effect of the difference between the linear prediction model and the nonlinear patient.
- **Heuristic tuning.** PID gains and MPC weights were tuned by trial and error. The prediction horizon (tested between 10 and 30) did not significantly affect performance, and the values were kept as conservative choices without further optimization.
- **Open question.** The increase from 11 to 14 patients outside the band with integral action requires further verification.
- **Simulation only.** All results come from virtual patients; no clinical validation was performed.
- **Future development.** Patient-specific model adaptation, since controller design and model personalization are both necessary and neither can replace the other.

## Course-Provided Material and Data

The following material comes from the course and is **not included** in this repository:

- the patient simulator, based on a nonlinear PK-PD model, and the parameter files of the 100 virtual subjects (the `Sources/` folder: `loadPatientParameter`, `loadSimulationParameter`, `measureINR`, `warfarin_PKPD_model` and the `patient#NNN.mat` files);
- the `Patient` block of the Simulink schemes, which wraps that simulator;
- the condensed MPC functions of course Lab 4 (`BuildCondendsedMPCmatrices.m`, called by the scripts, and `compute_MPC_control_noDist.m`), reused with the system matrices, weights and constraints adapted to the warfarin model.

The controllers, the Simulink schemes, the analysis scripts and the figures are original work for this project. No real patient data are used.

## References

- *Control of Biological Systems*, course material and final project assignment "Closed-loop Suggestions for Anticoagulant Therapy" (Prof. Simone Del Favero), University of Padova, A.Y. 2025–2026.

## License

See the [LICENSE](LICENSE) file.
