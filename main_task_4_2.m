%-----------------
%% MAIN TASK 4.2
%-----------------

clear all; close all; clc

addpath(genpath('Sources'))

simulationParameters=loadSimulationParameter; 
patientParameters = loadPatientParameter('patient#001');

% Task 4.2: MPC with Integral Action, with constraints
a = 0.84; 
b = 0.05;
AugModel.A = [a, b; 0, 1];
AugModel.B = [b;1];
AugModel.M = zeros(2,0);

PH = 20;
Q = 10;
R = 0.001;
du_ref = 0;

% Two calls to BuildCondendsedMPCmatrices on the same augmented model,
% with different output channel C (see report)
AugModel.C = [1,0];
F_dummy = [-1;1];
f_dummy = [1e6; 1e6];
condensedTrack = BuildCondendsedMPCmatrices(AugModel, R, Q, F_dummy,f_dummy, PH);

AugModel.C = [0,1];
condensedU = BuildCondendsedMPCmatrices(AugModel, 0, 0, F_dummy, f_dummy, PH);

sim('simulink_scheme4_2.slx', [0, simulationParameters.T_sim]);

% Figure - patient#001
figure
ax(1) = subplot(211); hold on
t_vec = SystemOutput.time;
INR_ref_vec = ones(size(t_vec)); INR_ref_vec(t_vec>=48)=2.5;
stairs(t_vec, INR_ref_vec, '--k','LineWidth',1.5)
stairs(SystemOutput.time, exp(SystemOutput.signals.values), 'LineWidth',1.5)
plot([0 simulationParameters.T_sim],[2 2],'k-')
plot([0 simulationParameters.T_sim],[3 3],'k-')
ylabel('INR [dimensionless]'); xlabel('Time [Hours]')
legend('Reference INR','MPC velocity-form + constraint (patient#001)','Location','NW')
title('Task 4.2 - MPC with Integral Action (constraint u>=0)')
grid on

ax(2) = subplot(212);
stairs(ControlAction.time, ControlAction.signals.values, 'LineWidth',1.5)
hold on
plot([0 simulationParameters.T_sim],[0 0],'k--')
ylabel('Dose [mg]'); xlabel('Time [Hours]')
grid on
linkaxes(ax,'x')

% Mean and std on the population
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
    sim('simulink_scheme4_2.slx', [0, simulationParameters.T_sim]);

    % Saving the simulation results: time, rime dose, INR and
    % dose
    if i == 1
        time = SystemOutput.time;
        time_dose = ControlAction.time;
        INR_all = zeros(length(time), N_patients);
        dose_all = zeros(length(time_dose), N_patients);
    end

    INR_all(:,i) = exp(SystemOutput.signals.values); % temporal INR profile of the patient i
    dose_all(:,i) = ControlAction.signals.values;% temporal dose profile of the patient i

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

mean_INR = mean(INR_all,2);
std_INR = std(INR_all,0,2);
mean_dose = mean(dose_all,2);
std_dose = std(dose_all,0,2);

INR_ref_vect = ones(size(time));
INR_ref_vect(time >= 48) = 2.5;

% Figure
figure
ax(1) = subplot(211); hold on
for i = 1:N_patients
    stairs(time, INR_all(:,i));
end
stairs(time, INR_ref_vect, '--k', 'LineWidth', 2)
plot([time(1) time(end)], [2 2], 'k-', 'LineWidth', 1)
plot([time(1) time(end)], [3 3], 'k-', 'LineWidth', 1)
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
title('Task 4.2 - INR (100 patients, MPC + Integral Action)')
grid on

ax(2) = subplot(212); hold on
for i = 1:N_patients
    stairs(time_dose, dose_all(:,i));
end
ylabel('Dose [mg]')
xlabel('Time [Hours]')
title('Task 4.2 - Warfarin Dose (100 patients, MPC)')
grid on
linkaxes(ax, 'x')

% Figure: Mean +/- 1 std (versione a gradino)
figure
ax2(1) = subplot(211); hold on
[xu,yu] = stairs(time, mean_INR+std_INR);
[xl,yl] = stairs(time, mean_INR-std_INR);
fill([xu;flipud(xl)],[yu;flipud(yl)],[0.3 0.3 1],'FaceAlpha',0.25,'EdgeColor','none')
h1 = stairs(time, INR_ref_vect, '--k', 'LineWidth', 1.5);
h2 = stairs(time, mean_INR, 'b', 'LineWidth', 1.5);
plot([time(1) time(end)], [2 2], 'k-')
plot([time(1) time(end)], [3 3], 'k-')
legend([h1 h2], {'Reference INR','mean INR (MPC+Integral action)'}, 'Location', 'NW')
ylabel('INR [dimensionless]'); xlabel('Time [Hours]')
title('Task 4.2 - Mean \pm 1 std - INR (MPC)')
grid on

ax2(2) = subplot(212); hold on
[xud,yud] = stairs(time_dose, mean_dose+std_dose);
[xld,yld] = stairs(time_dose, mean_dose-std_dose);
fill([xud;flipud(xld)],[yud;flipud(yld)],[0.3 0.3 1],'FaceAlpha',0.25,'EdgeColor','none')
stairs(time_dose, mean_dose, 'b', 'LineWidth', 1.5)
legend('mean \pm 1 std','mean dose')
ylabel('Dose [mg]'); xlabel('Time [Hours]')
title('Task 4.2 - Mean \pm 1 std - Warfarin Dose (MPC)')
grid on