%% --- Simulink Analysis ---
clear; clc;
modelName = 'Project_Simulink'; 
load_system(modelName); 

% --- 1. Global Parameters ---
T_sym = 0.01; 
T_samp = 0.001; 
N = T_sym / T_samp;
M_values = [2, 4, 8, 16, 32];           
SNR_values = [0, 1, 2, 4, 8, 16, 32]; 

% --- Pulse Shaping Configuration ---
pulse_shape = 'rrc'; % Switch to 'rect' or 'rrc'

if strcmp(pulse_shape, 'rect')
    % Rectangular Pulse
    tx_filter = ones(1, N);
    rx_filter = fliplr(tx_filter) / N;
    ds_phase = N - 1;          
    delay_symbols = 1;         
    
elseif strcmp(pulse_shape, 'rrc')
    % Root Raised Cosine Pulse
    rolloff = 0.5;             
    span = 6;                  
    
    % Generate base RRC (Energy = 1)
    h = rcosdesign(rolloff, span, N, 'sqrt');
    
    tx_filter = h * sqrt(N);
    rx_filter = fliplr(tx_filter) / N;     
    
    ds_phase = 0;              
    delay_symbols = span;      
else
    error('Invalid pulse shape selected.');
end

resultsTable = table();

%% --- 2. Simulation Loop ---
for M = M_values
    k = log2(M);
    P_sig = (M^2 - 1) / 3; 
    
    rx_delay_bits = delay_symbols * k; 

    % Export variables to the base workspace
    assignin('base', 'M', M);
    assignin('base', 'k', k);
    assignin('base', 'P_sig', P_sig);
    assignin('base', 'T_sym', T_sym);
    assignin('base', 'T_samp', T_samp);
    assignin('base', 'N', N);
    assignin('base', 'tx_filter', tx_filter);
    assignin('base', 'rx_filter', rx_filter);
    assignin('base', 'ds_phase', ds_phase);
    assignin('base', 'rx_delay_bits', rx_delay_bits);

    for SNR_dB = SNR_values
        fprintf('Processing: %s Filter, M=%d, SNR=%d dB\n', upper(pulse_shape), M, SNR_dB);
        assignin('base', 'SNR_dB', SNR_dB);
        
        try
            simOut = sim(modelName, 'ReturnWorkspaceOutputs', 'on');
            
            if isa(simOut.ber_results, 'timeseries')
                rawData = simOut.ber_results.Data;
            else
                rawData = simOut.ber_results; 
            end
            
            newRow = table(M, SNR_dB, rawData(end,1), rawData(end,2), rawData(end,3), ...
                'VariableNames', {'M_PAM', 'SNR_dB', 'BER', 'ErrorCount', 'TotalBits'});
            resultsTable = [resultsTable; newRow];
        catch ME
            fprintf('Error at M=%d, SNR=%d: %s\n', M, SNR_dB, ME.message);
        end
    end
end

%% --- 3. Final Results ---
fprintf('\n--- Final Simulation Results (%s) ---\n', upper(pulse_shape));
disp(resultsTable);

filename = sprintf('Simulink_Analysis_Results_%s.csv', upper(pulse_shape));
writetable(resultsTable, filename);
fprintf('Results successfully saved to %s\n', filename);