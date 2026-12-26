%---------------
%% MAIN TASK 2
%---------------
clear all; close all; clc

addpath(genpath('Sources'))

% Simulation parameters
simulationParameters=loadSimulationParameter;   

% Select Task of interset
sub_task = 1;

% Load Task Paramters + Load Controller Parameters
    switch sub_task
        
        % TASK 2.1: linear VS nonlinear model patient#001
        case 1
                
            patientParameters=loadPatientParameter('patient#001'); %parameters of the patient of interest
            
            % SystemModel function:
            SystemModel.A = 0.84;
            SystemModel.B = 0.05;
            SystemModel.C = 1;

            % Simulation
            sim('simulink_scheme2.slx', [0, simulationParameters.T_sim]);
            
            % Figure
            figure   
            % INR
            ax(1) = subplot(211);
            hold on 
            h(1) = stairs(INR_nonlinear.time, INR_nonlinear.signals.values, '--k','Linewidth', 1.5);
            h(2) = stairs(INR_linear.time, INR_linear.signals.values, 'Linewidth', 1);
            plot([INR_nonlinear.time(1) INR_nonlinear.time(end)],[log(2) log(2)], 'k-')
            plot([INR_nonlinear.time(1) INR_nonlinear.time(end)],[log(3) log(3)], 'k-')
            legend(h, {'Non linear ln(INR)','Linear ln(INR)'},'Location','NW')
            ylabel('ln(INR)')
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

        
        case 2
            % TASK 2.2: linear VS nonlinear model population
            
            % SystemModel function:
            SystemModel.A = 0.84;
            SystemModel.B = 0.05;
            SystemModel.C = 1;

            N_patients = 100; %number of patients
            INR_nonlinear_all = []; % empty INR array
            INR_linear_all = []; % empty INR array
            time = [];  % empty time array


            for i =1:N_patients
                % Chooose the patient i
                patient_number = sprintf('patient#%03d',i);
                % Load the patient parameters
                patientParameters=loadPatientParameter(patient_number);
                % Simulate
                sim('simulink_scheme2.slx', [0, simulationParameters.T_sim]);

                % Saving simulation results
                if i == 1
                    time = INR_nonlinear.time;
                    INR_nonlinear_all = zeros(length(time), N_patients);
                    INR_linear_all = zeros(length(time), N_patients);
                end
            
                INR_nonlinear_all(:,i) = INR_nonlinear.signals.values; % temporal INR profile of the patient i
                INR_linear_all(:,i) = INR_linear.signals.values;% temporal dose profile of the patient i
            
            end

            % Computation of mean and standard deviation (INR and dose)
            mean_INR_nonlinear = mean(INR_nonlinear_all,2);
            std_INR_nonlinear = std(INR_nonlinear_all,0,2);
            mean_INR_linear_all = mean(INR_linear_all,2);
            std_INR_linear_all = std(INR_linear_all,0,2);
            
        % Spaghetti plot
        figure
        hold on
        for i = 1:N_patients
            stairs(time, INR_nonlinear_all(:,i));
        end
        stairs(time, mean_INR_linear_all, 'LineWidth', 3);
        plot([time(1) time(end)], [log(2) log(2)], 'k-', 'LineWidth', 1)
        plot([time(1) time(end)], [log(3) log(3)], 'k-', 'LineWidth', 1)
        
        title('Nonlinear vs Linear ln(INR)')
        ylabel('ln(INR)')
        xlabel('Time [Hours]')
        legend('Nonlinear Model','Linear model','Location','NW')
        grid on
        
        % Mean +/- 1 std 
        figure
        ax(1) = subplot(211);
        hold on
        [xu,yu]   = stairs(time, mean_INR_nonlinear+std_INR_nonlinear); 
        [xl,yl]   = stairs(time, mean_INR_nonlinear-std_INR_nonlinear);
        fill([xu;flipud(xl)],[yu;flipud(yl)],[0.2 0.2 1],'FaceAlpha',0.2,'EdgeColor','none')
        h1 = stairs(time, mean_INR_nonlinear, 'b','LineWidth',1.5);
        
        [xu2,yu2] = stairs(time, mean_INR_linear_all+std_INR_linear_all);   
        [xl2,yl2] = stairs(time, mean_INR_linear_all-std_INR_linear_all);
        fill([xu2;flipud(xl2)],[yu2;flipud(yl2)],[1 0.2 0.2],'FaceAlpha',0.2,'EdgeColor','none')
        h2 = stairs(time, mean_INR_linear_all, 'r','LineWidth',1.5);
        plot([INR_nonlinear.time(1) INR_nonlinear.time(end)],[log(2) log(2)], 'k-')
        plot([INR_nonlinear.time(1) INR_nonlinear.time(end)],[log(3) log(3)], 'k-')   
        legend([h1 h2],{'Nonlinear ln(INR)','Linear ln(INR)'},'Location','NW')
        ylabel('ln(INR)'); xlabel('Time [Hours]')
        title('Mean \pm 1 std of ln(INR) (100 patients)')
        ylim([0, 2])
        grid on

        ax(2) = subplot(212);
        stairs( warfarin_dose.time, warfarin_dose.signals.values, 'Linewidth', 1.5);
        ylabel('Dose [mg]')
        xlabel('Time [Hours]')   
        legend('Warfarin Dose','Location','SE')
        grid on 
    
        linkaxes(ax, 'x')
        
    end

