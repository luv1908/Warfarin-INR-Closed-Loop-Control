%-----------------
%% MAIN TASK 1.2
%-----------------
clear all; close all; clc

addpath(genpath('Sources'))

% Simulation parameters
simulationParameters=loadSimulationParameter; 

% PID control of the population
PIDparams.kp = 7;
PIDparams.ki = 0.05;
PIDparams.kd = 0;
PIDparams.Ts = simulationParameters.Ts;

N_patients = 100; %number of patients
INR_all = []; % empty INR array
dose_all = []; % empty dose array
time = [];  % empty time array
time_dose = [];  % empty time dose array


for i =1:N_patients
    % Choose the patient i
    patient_number = sprintf('patient#%03d',i);
    % Load the patient parameters
    patientParameters=loadPatientParameter(patient_number);
    % Simulate
    sim('simulink_scheme1.slx', [0, simulationParameters.T_sim]);
    
    % Saving results
    if i == 1
        time = INR.time;
        time_dose = warfarin_dose.time;
        INR_all = zeros(length(time), N_patients);
        dose_all = zeros(length(time_dose), N_patients);
    end

    INR_all(:,i) = INR.signals.values; % temporal INR profile of the patient i
    dose_all(:,i) = warfarin_dose.signals.values;% temporal dose profile of the patient i

end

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
stairs(time, INR_r.signals.values, '--k', 'LineWidth', 2)
plot([time(1) time(end)], [2 2], 'k-', 'LineWidth', 1)
plot([time(1) time(end)], [3 3], 'k-', 'LineWidth', 1)
ylim([0.5 4])
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
title('Spaghetti plot - INR (100 patients)')
grid on

ax(2) = subplot(212); hold on
for i = 1:N_patients
    stairs(time_dose, dose_all(:,i));
end
ylabel('Dose [mg]')
xlabel('Time [Hours]')
title('Spaghetti plot - Warfarin Dose (100 patients)')
grid on
linkaxes(ax, 'x')

% Figure 2: mean +/- 1 std envelope
figure
ax2(1) = subplot(211); hold on

[xs_u, ys_u] = stairs(time, mean_INR + std_INR);
[xs_l, ys_l] = stairs(time, mean_INR - std_INR);

fill([xs_u; flipud(xs_l)], [ys_u; flipud(ys_l)], ...
     [0.3 0.3 1], 'FaceAlpha', 0.25, 'EdgeColor', 'none')

h1 = stairs(time, INR_r.signals.values, '--k', 'LineWidth', 1.5);
h2 = stairs(time, mean_INR, 'b', 'LineWidth', 1.5);
plot([time(1) time(end)], [2 2], 'k-')
plot([time(1) time(end)], [3 3], 'k-')
ylim([0.5 4])
legend([h1 h2], {'Reference INR','mean INR'}, 'Location', 'NW')
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
title('Mean \pm 1 std - INR')
grid on

ax2(2) = subplot(212); hold on
[xs_ud, ys_ud] = stairs(time_dose, mean_dose + std_dose);
[xs_ld, ys_ld] = stairs(time_dose, mean_dose - std_dose);

fill([xs_ud; flipud(xs_ld)], [ys_ud; flipud(ys_ld)], ...
     [0.3 0.3 1], 'FaceAlpha', 0.25, 'EdgeColor', 'none')
stairs(time_dose, mean_dose, 'b', 'LineWidth', 1.5)
legend('mean \pm 1 std','mean dose')
ylabel('Dose [mg]')
xlabel('Time [Hours]')
title('Mean \pm 1 std - Warfarin Dose')
grid on
linkaxes(ax2, 'x')