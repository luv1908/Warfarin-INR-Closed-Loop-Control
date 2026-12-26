%---------------
%% MAIN TASK 3.2
%---------------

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

% Task 3.2: MPC for patient #001

patientParameters = loadPatientParameter('patient#001');
sim('simulink_scheme3_2.slx',[0, simulationParameters.T_sim]);

figure
ax(1) = subplot(211); hold on
stairs(y_ref_log.time,    exp(y_ref_log.signals.values),    '--k','LineWidth',1.5)
stairs(SystemOutput.time, exp(SystemOutput.signals.values), 'LineWidth',1.5)
plot([0 simulationParameters.T_sim],[2 2],'k-')
plot([0 simulationParameters.T_sim],[3 3],'k-')
ylabel('INR [dimensionless]'); xlabel('Time [Hours]')
legend('Reference INR','MPC output (nonlinear patient#001)','Location','NW')
title('Task 3.2 - MPC on nonlinear patient#001')
grid on

ax(2) = subplot(212);
stairs(ControlAction.time, ControlAction.signals.values, 'LineWidth',1.5)
hold on
stairs([0 simulationParameters.T_sim], simulationParameters.u_max*[1 1], '--k')
stairs([0 simulationParameters.T_sim], simulationParameters.u_min*[1 1], '--k')
ylabel('Dose [mg]'); xlabel('Time [Hours]')
grid on
linkaxes(ax,'x')