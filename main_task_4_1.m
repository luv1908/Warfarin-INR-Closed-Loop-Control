%-----------------
%% MAIN TASK 4.1
%-----------------

clear all; close all; clc

addpath(genpath('Sources'))

simulationParameters=loadSimulationParameter; 
patientParameters = loadPatientParameter('patient#001');


% Task 4.1: MPC with Integral Action, no constraints

% Augmented state xi(k)=[x(k); u(k-1)], decision variable Delta_u(k)=u(k)-u(k-1)
% xi(k+1) = [[a,b];[0,1]]*xi(k) + [b;1]*Delta_u(k),  y(k)=[1,0]*xi(k) (see report)
a = 0.84; 
b = 0.05;
AugModel.A = [a, b; 0, 1];
AugModel.B = [b;1];
AugModel.C = [1, 0]; % output channel for tracking cost: y(k) = x(k)
AugModel.M = zeros(2,0); % disturbance

PH = 20;
Q = 10;
R = 0.001;
du_ref = 0;

% No Constraints: F,f are set to very small (+/-1e6) so they never become active, 
% effectively disabling the constraint 
F = [-1; 1];
f = [1e6; 1e6];

condensedMatrices = BuildCondendsedMPCmatrices(AugModel, R, Q, F, f, PH);

sim('simulink_scheme4_1.slx',[0, simulationParameters.T_sim]);

% Figure - patient#001
figure
ax(1) = subplot(211); hold on
stairs(y_ref_log.time,    exp(y_ref_log.signals.values),    '--k','LineWidth',1.5)
stairs(SystemOutput.time, exp(SystemOutput.signals.values), 'LineWidth',1.5)
plot([0 simulationParameters.T_sim],[2 2],'k-')
plot([0 simulationParameters.T_sim],[3 3],'k-')
ylabel('INR [dimensionless]'); xlabel('Time [Hours]')
legend('Reference INR','MPC velocity-form (patient#001)','Location','NW')
title('Task 4.1 - MPC with Integral Action (no constraints)')
grid on

ax(2) = subplot(212);
stairs(ControlAction.time, ControlAction.signals.values, 'LineWidth',1.5)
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
    sim('simulink_scheme4_1.slx', [0, simulationParameters.T_sim]);

    % Saving the simulation results
    if i == 1
        time = SystemOutput.time;
        time_dose = ControlAction.time;
        INR_all = zeros(length(time), N_patients);
        dose_all = zeros(length(time_dose), N_patients);
    end

    INR_all(:,i) = exp(SystemOutput.signals.values); % temporal INR profile of the patient i
    dose_all(:,i) = ControlAction.signals.values;% temporal dose profile of the patient i

end

mean_INR = mean(INR_all,2);
std_INR = std(INR_all,0,2);
mean_dose = mean(dose_all,2);
std_dose = std(dose_all,0,2);

INR_ref_vect = ones(size(time));
INR_ref_vect(time >= 48) = 2.5;

% Figure: patient001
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
title('Task 4.1 - Spaghetti plot INR (100 patients, MPC + Integral Action)')
grid on

ax(2) = subplot(212); hold on
for i = 1:N_patients
    stairs(time_dose, dose_all(:,i));
end
ylabel('Dose [mg]')
xlabel('Time [Hours]')
title('Task 4.1 - Spaghetti plot Warfarin Dose (100 patients, MPC)')
grid on
linkaxes(ax, 'x')

% Figure: Mean +/- 1 std 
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
title('Task 4.1 - Mean \pm 1 std - INR (MPC)')
grid on

ax2(2) = subplot(212); hold on
[xud,yud] = stairs(time_dose, mean_dose+std_dose);
[xld,yld] = stairs(time_dose, mean_dose-std_dose);
fill([xud;flipud(xld)],[yud;flipud(yld)],[0.3 0.3 1],'FaceAlpha',0.25,'EdgeColor','none')
stairs(time_dose, mean_dose, 'b', 'LineWidth', 1.5)
legend('mean \pm 1 std','mean dose')
ylabel('Dose [mg]'); xlabel('Time [Hours]')
title('Task 4.1 - Mean \pm 1 std - Warfarin Dose (MPC)')
grid on
linkaxes(ax2, 'x')