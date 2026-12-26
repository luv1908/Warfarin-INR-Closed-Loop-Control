%-----------------
%% MAIN TASK 1.1
%-----------------
clear all; close all; clc

addpath(genpath('Sources'))

% Simulation parameters
simulationParameters=loadSimulationParameter;   

patientParameters=loadPatientParameter('patient#001'); %parameters of the patient of interest
            
% controller_PID.m function:
PIDparams.kp = 7; % proportional gain to satisfy 2<=INR<=3 within t=168h
PIDparams.ki = 0.05; % integrative gain eliminates steady-state error
PIDparams.kd = 0; % derivative gain unnecessary
PIDparams.Ts = simulationParameters.Ts;

% Simulation
sim('simulink_scheme1.slx', [0, simulationParameters.T_sim]);

% Figure
figure  
% INR
ax(1) = subplot(211);
hold on 
h(1) = stairs(INR_r.time, INR_r.signals.values, '--k','Linewidth', 1.5);
h(2) = stairs(INR.time, INR.signals.values, 'Linewidth', 1);
plot([INR.time(1) INR.time(end)],[2 2],'k-')
plot([INR.time(1) INR.time(end)],[3 3],'k-')

ylim([0.5 4])

legend(h, {'Reference INR','measured INR'},'Location','NW')
ylabel('INR [dimensionless]')
xlabel('Time [Hours]')
grid on 

% Warfarin
ax(2) = subplot(212); 

stairs( warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1.5);
ylabel('Dose [mg]')

xlabel('Time [Hours]')   
legend('Warfarin Dose','Location','SE')
grid on 

linkaxes(ax, 'x')