%-----------------
%% MAIN TASK 3.3
%-----------------

clear all; close all; clc

addpath(genpath('Sources'))

simulationParameters=loadSimulationParameter;   
            
% Use of SystemModel function:
SystemModel.A = 0.84;
SystemModel.B = 0.05;
SystemModel.C = 1;
SystemModel.M = zeros(1,0); % no disturbances

PH = 30; % days, prediction horizon, see report 
Q = 10; % output tracking weight
R = 0.001; % control effort weight, see report

u_0 = 0; % nominal input reference (u_ref), not true steady state input

% Constraints 0 <= u(k) <= u_max, expressed in F*u<=f form:
F = [-1 
    1];

f = [-simulationParameters.u_min 
    simulationParameters.u_max];

condensedMatrices = BuildCondendsedMPCmatrices(SystemModel, R, Q, F, f, PH);

% Matrix Dimentions used inside the Simulink compute_MPC_control_noDist block :
n = size(SystemModel.A,1);
p = size(SystemModel.C,1);
m_input = size(SystemModel.B,2);

% Task 3.3: MPC for the population

N_patients = 100; %number of patients
INR_all = []; % empty INR array
dose_all = []; % empty dose array
time = [];  % empty time array
time_dose = [];  % empty time dose array


for i =1:N_patients
    % Chooose the patient i
    patient_number = sprintf('patient#%03d',i);
    % Load the patient parameters
    patientParameters=loadPatientParameter(patient_number);
    % Simulate
    sim('simulink_scheme3_2.slx', [0, simulationParameters.T_sim]);

    % Saving the simulation results: time, rime dose, INR and
    % dose
    if i == 1
        time = SystemOutput.time;
        time_dose = ControlAction.time;
        INR_all = zeros(length(time), N_patients);
        dose_all = zeros(length(time_dose), N_patients);
        INR_ref_profile = exp(y_ref_log.signals.values);
    end

    INR_all(:,i) = exp(SystemOutput.signals.values); % temporal INR profile of the patient i
    dose_all(:,i) = ControlAction.signals.values(:,1);% temporal dose profile of the patient i

end

% Number of patients that violate the 2<=INR<=3 band for t>=168h
mask_t = time >= 168;
violates = false(N_patients,1);

for i = 1:N_patients
    INR_i = INR_all(mask_t, i);
    violates(i) = any(INR_i < 2) || any(INR_i > 3);
end

n_violations = sum(violates);
fprintf('Number of patients that violate 2<=INR<=3 for t>=168h: %d over %d\n', n_violations, N_patients)


% Computation of mean and standard deviation (INR and dose)
mean_INR = mean(INR_all,2);
std_INR = std(INR_all,0,2);
mean_dose = mean(dose_all,2);
std_dose = std(dose_all,0,2);

% Figure 1: Spaghetti plot
figure
ax(1) = subplot(211); hold on
for i = 1:N_patients
    stairs(time, INR_all(:,i));
end
stairs(time, INR_ref_profile, '--k', 'LineWidth', 2)
plot([time(1) time(end)], [2 2], 'k-', 'LineWidth', 1)
plot([time(1) time(end)], [3 3], 'k-', 'LineWidth', 1)
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
title('Task 3.3 - Spaghetti plot INR (100 patients, MPC)')
grid on

ax(2) = subplot(212); hold on
for i = 1:N_patients
    stairs(time_dose, dose_all(:,i));
end
ylabel('Dose [mg]')
xlabel('Time [Hours]')
title('Task 3.3 - Spaghetti plot Warfarin Dose (100 patients, MPC)')
grid on
linkaxes(ax, 'x')

% Figure 2: Mean +/- 1 std (versione a gradino)
figure
ax2(1) = subplot(211); hold on
[xu,yu] = stairs(time, mean_INR+std_INR);
[xl,yl] = stairs(time, mean_INR-std_INR);
fill([xu;flipud(xl)],[yu;flipud(yl)],[0.3 0.3 1],'FaceAlpha',0.25,'EdgeColor','none')
h1 = stairs(time, INR_ref_profile, '--k', 'LineWidth', 1.5);
h2 = stairs(time, mean_INR, 'b', 'LineWidth', 1.5);
plot([time(1) time(end)], [2 2], 'k-')
plot([time(1) time(end)], [3 3], 'k-')
legend([h1 h2], {'Reference INR','mean INR (MPC)'}, 'Location', 'NW')
ylabel('INR [dimensionless]'); xlabel('Time [Hours]')
title('Task 3.3 - Mean \pm 1 std - INR (MPC)')
grid on

ax2(2) = subplot(212); hold on
[xud,yud] = stairs(time_dose, mean_dose+std_dose);
[xld,yld] = stairs(time_dose, mean_dose-std_dose);
fill([xud;flipud(xld)],[yud;flipud(yld)],[0.3 0.3 1],'FaceAlpha',0.25,'EdgeColor','none')
stairs(time_dose, mean_dose, 'b', 'LineWidth', 1.5)
legend('mean \pm 1 std','mean dose')
ylabel('Dose [mg]'); xlabel('Time [Hours]')
title('Task 3.3 - Mean \pm 1 std - Warfarin Dose (MPC)')
grid on
linkaxes(ax2, 'x')