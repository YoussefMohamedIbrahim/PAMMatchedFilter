%% --- MATLAB Analysis ---
clear; clc;

% 1. Global Parameters
M_values = [2, 4, 8, 16, 32];           
SNR_values = [0, 1, 2, 4, 8, 16, 32]; 
NumSymbols = 100000; 
T_sym = 0.01; 
T_samp = 0.001; 
N = T_sym / T_samp;             

% --- Pulse Shaping Configuration ---
pulse_shape = 'rrc'; % Change to 'rect' or 'rrc'

if strcmp(pulse_shape, 'rect')
    ds_phase = N;              
    delay_symbols = 0;         
    
elseif strcmp(pulse_shape, 'rrc')
    rolloff = 0.5;             
    span = 6;                  
    h = rcosdesign(rolloff, span, N, 'sqrt');
    tx_filter = h * sqrt(N);   
    rx_filter = fliplr(tx_filter) / N; 
    ds_phase = 1; 
    delay_symbols = span;      
end

matlabResults = table();

%% --- Simulation Loop ---
for M = M_values
    k = log2(M);
    
    for SNR_dB = SNR_values
        % --- 1. SOURCE ---
        tx_bits = randi([0 1], 1, NumSymbols * k);

        % --- 2. MODULATION ---
        tx_integers = bi2de(reshape(tx_bits, k, []).', 'left-msb').';
        pam_levels = 2 * tx_integers - (M - 1);
        
        % --- 3. PULSE SHAPING & CHANNEL ---
        if strcmp(pulse_shape, 'rect')
            % RECT PATH
            tx_waveform = repelem(pam_levels, N);
            rx_noisy = awgn(tx_waveform, SNR_dB, 'measured');
            mf_output = movsum(rx_noisy, [N-1 0]) / N;
        else
            % RRC PATH
            tx_upsampled = zeros(1, length(pam_levels) * N);
            tx_upsampled(1:N:end) = pam_levels;
            tx_waveform = conv(tx_upsampled, tx_filter, 'same');
            rx_noisy = awgn(tx_waveform, SNR_dB, 'measured');
            mf_output = conv(rx_noisy, rx_filter, 'same');
        end

        % --- 4. DETECTOR ---
        rx_sampled = mf_output(ds_phase : N : end);
        rx_sampled = rx_sampled(1:length(tx_integers)); 
        
        rx_integers = round((rx_sampled + (M - 1)) / 2);
        rx_integers(rx_integers > M-1) = M-1; 
        rx_integers(rx_integers < 0) = 0;

        rx_bits_matrix = de2bi(rx_integers, k, 'left-msb');
        rx_bits = reshape(rx_bits_matrix.', 1, []);

        % --- 5. BER CALCULATION ---
        if strcmp(pulse_shape, 'rect')
            skip_bits = 0;
        else
            skip_bits = ceil(delay_symbols / 2) * k;
        end
        
        idx_range = (skip_bits + 1) : (length(tx_bits) - skip_bits);
        num_errors = sum(tx_bits(idx_range) ~= rx_bits(idx_range));
        bits_to_compare = length(idx_range);
        BER = num_errors / bits_to_compare;

        newRow = table(M, SNR_dB, BER, num_errors, bits_to_compare, ...
            'VariableNames', {'M_PAM', 'SNR_dB', 'BER', 'ErrorCount', 'TotalBits'});
        matlabResults = [matlabResults; newRow];
    end
end

%% --- Final Results & File Writing ---
fprintf('\n--- MATLAB Implementation Results (%s) ---\n', upper(pulse_shape));
disp(matlabResults);

% Write to CSV
outputFilename = sprintf('MATLAB_Analysis_Results_%s.csv', upper(pulse_shape));
writetable(matlabResults, outputFilename);
fprintf('Results written to: %s\n', outputFilename);