clc; clear; close all;

%% 1. Load Data
try
    matlab_rect = readtable('MATLAB_Analysis_Results_RECT.csv');
    simulink_rect = readtable('Simulink_Analysis_Results_RECT.csv');
    matlab_rrc = readtable('MATLAB_Analysis_Results_RRC.csv');
    simulink_rrc = readtable('Simulink_Analysis_Results_RRC.csv');
catch
    error('Could not find one or more CSV files. Please ensure you have run both MATLAB and Simulink for RECT and RRC and saved the CSVs with the correct names.');
end

M_values = unique(matlab_rect.M_PAM);
colors = lines(length(M_values)); % Distinct colors for different M
marker_matlab = 'o';
marker_simulink = 'x';

% --- Simulation Global Parameters ---
N = 10;
snr_smooth = linspace(0, 35, 100);

%% Figure 1: Rectangular Pulse - MATLAB vs Simulink vs Theory
figure('Name', 'Fig 1: Rectangular Pulse BER vs SNR', 'Position', [100, 100, 800, 600]);
hold on;
for i = 1:length(M_values)
    M = M_values(i);
    
    % 1. MATLAB Simulation
    idx_m = matlab_rect.M_PAM == M;
    ber_m = max(matlab_rect.BER(idx_m), 1e-6);
    semilogy(matlab_rect.SNR_dB(idx_m), ber_m, ['-' marker_matlab], 'Color', colors(i,:), ...
        'LineWidth', 1.5, 'MarkerSize', 6, 'DisplayName', sprintf('MATLAB M=%d', M));
    
    % 2. Simulink Simulation
    idx_s = simulink_rect.M_PAM == M;
    ber_s = max(simulink_rect.BER(idx_s), 1e-6);
    semilogy(simulink_rect.SNR_dB(idx_s), ber_s, ['--' marker_simulink], 'Color', colors(i,:), ...
        'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', sprintf('Simulink M=%d', M));
        
    % 3. Theoretical Curve (Q-Function)
    snr_linear = 10.^(snr_smooth / 10);
    arg = sqrt((3 * N * snr_linear) / (M^2 - 1));
    ps = (2 * (M - 1) / M) * 0.5 .* erfc(arg / sqrt(2));
    pb = max(ps / log2(M), 1e-6);
    semilogy(snr_smooth, pb, ':', 'Color', colors(i,:), 'LineWidth', 2, 'DisplayName', sprintf('Theory M=%d', M));
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]);
xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('Rectangular Pulse: BER vs SNR (MATLAB vs. Simulink vs. Theory)', 'FontWeight', 'bold');
legend('Location', 'southwest', 'NumColumns', 3);
hold off;

%% Figure 2: RRC Pulse - MATLAB vs Simulink vs Theory
figure('Name', 'Fig 2: RRC Pulse BER vs SNR', 'Position', [150, 150, 800, 600]);
hold on;
for i = 1:length(M_values)
    M = M_values(i);
    
    % 1. MATLAB Simulation
    idx_m = matlab_rrc.M_PAM == M;
    ber_m = max(matlab_rrc.BER(idx_m), 1e-6);
    semilogy(matlab_rrc.SNR_dB(idx_m), ber_m, ['-' marker_matlab], 'Color', colors(i,:), ...
        'LineWidth', 1.5, 'MarkerSize', 6, 'DisplayName', sprintf('MATLAB M=%d', M));
    
    % 2. Simulink Simulation
    idx_s = simulink_rrc.M_PAM == M;
    ber_s = max(simulink_rrc.BER(idx_s), 1e-6);
    semilogy(simulink_rrc.SNR_dB(idx_s), ber_s, ['--' marker_simulink], 'Color', colors(i,:), ...
        'LineWidth', 1.5, 'MarkerSize', 8, 'DisplayName', sprintf('Simulink M=%d', M));
        
    % 3. Theoretical Curve (Q-Function)
    snr_linear = 10.^(snr_smooth / 10);
    arg = sqrt((3 * N * snr_linear) / (M^2 - 1));
    ps = (2 * (M - 1) / M) * 0.5 .* erfc(arg / sqrt(2));
    pb = max(ps / log2(M), 1e-6);
    semilogy(snr_smooth, pb, ':', 'Color', colors(i,:), 'LineWidth', 2, 'DisplayName', sprintf('Theory M=%d', M));
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]);
xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('Root Raised Cosine (RRC): BER vs SNR (Simulation vs. Theory)', 'FontWeight', 'bold');
legend('Location', 'southwest', 'NumColumns', 3);
hold off;

%% Figure 3: Pulse Shape Comparison (Rect vs RRC vs Theory) for M=2 and M=8
figure('Name', 'Fig 3: Pulse Shape Impact', 'Position', [200, 200, 800, 600]);
hold on;
compare_M = [2, 8];
c_idx = [1, 3];

for i = 1:length(compare_M)
    M = compare_M(i);
    
    % Rectangular (MATLAB)
    idx_rect = matlab_rect.M_PAM == M;
    ber_rect = max(matlab_rect.BER(idx_rect), 1e-6);
    semilogy(matlab_rect.SNR_dB(idx_rect), ber_rect, '-^', 'Color', colors(c_idx(i),:), ...
        'LineWidth', 2, 'DisplayName', sprintf('RECT M=%d', M));
    
    % RRC (MATLAB)
    idx_rrc = matlab_rrc.M_PAM == M;
    ber_rrc = max(matlab_rrc.BER(idx_rrc), 1e-6);
    semilogy(matlab_rrc.SNR_dB(idx_rrc), ber_rrc, '--v', 'Color', colors(c_idx(i),:), ...
        'LineWidth', 2, 'DisplayName', sprintf('RRC M=%d', M));
        
    % Theoretical Baseline
    snr_linear = 10.^(snr_smooth / 10);
    arg = sqrt((3 * N * snr_linear) / (M^2 - 1));
    ps = (2 * (M - 1) / M) * 0.5 .* erfc(arg / sqrt(2));
    pb = max(ps / log2(M), 1e-6);
    semilogy(snr_smooth, pb, ':', 'Color', colors(c_idx(i),:), 'LineWidth', 2, 'DisplayName', sprintf('Theory M=%d', M));
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]);
xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('Impact of Pulse Shaping: Rectangular vs. RRC vs. Theory', 'FontWeight', 'bold');
legend('Location', 'southwest');
hold off;

%% Figure 4: BER vs M (PAM Levels) for Fixed SNR Values
figure('Name', 'Fig 4: BER vs M Levels', 'Position', [250, 250, 800, 600]);
hold on;
target_SNRs = [4, 8, 16];
c_snr = lines(length(target_SNRs));

for i = 1:length(target_SNRs)
    snr = target_SNRs(i);
    ber_vals = zeros(1, length(M_values));
    ber_theory_vals = zeros(1, length(M_values));
    
    for j = 1:length(M_values)
        M = M_values(j);
        
        % Simulation Extraction
        idx = (matlab_rrc.M_PAM == M) & (matlab_rrc.SNR_dB == snr);
        if any(idx)
            ber_vals(j) = max(matlab_rrc.BER(idx), 1e-6);
        end
        
        % Theoretical Calculation
        snr_linear = 10^(snr / 10);
        arg = sqrt((3 * N * snr_linear) / (M^2 - 1));
        ps = (2 * (M - 1) / M) * 0.5 * erfc(arg / sqrt(2));
        pb = ps / log2(M);
        ber_theory_vals(j) = max(pb, 1e-6);
    end
    
    plot(M_values, ber_vals, '-s', 'Color', c_snr(i,:), 'LineWidth', 2, ...
        'MarkerFaceColor', c_snr(i,:), 'DisplayName', sprintf('Sim SNR = %d dB', snr));
        
    plot(M_values, ber_theory_vals, ':', 'Color', c_snr(i,:), 'LineWidth', 2, ...
        'DisplayName', sprintf('Theory SNR = %d dB', snr));
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]);
xticks(M_values);
xlabel('Number of PAM Levels (M)', 'FontWeight', 'bold');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'bold');
title('System Degradation: BER vs. M for RRC Pulse (Simulation vs Theory)', 'FontWeight', 'bold');
legend('Location', 'northwest', 'NumColumns', 2);
hold off;

%% Figure 5: Theoretical Symbol Error Rate (SER) vs Bit Error Rate (BER)
figure('Name', 'Fig 5: SER vs BER', 'Position', [300, 300, 800, 600]);
hold on;
for i = 1:length(M_values)
    M = M_values(i);
    
    % Theoretical SER (Ps) and BER (Pb)
    snr_linear = 10.^(snr_smooth / 10);
    arg = sqrt((3 * N * snr_linear) / (M^2 - 1));
    ps = (2 * (M - 1) / M) * 0.5 .* erfc(arg / sqrt(2));
    pb = ps / log2(M);
    
    % Floor at 1e-6
    ps = max(ps, 1e-6);
    pb = max(pb, 1e-6);
    
    semilogy(snr_smooth, ps, '-', 'Color', colors(i,:), 'LineWidth', 2, 'DisplayName', sprintf('SER (P_s) M=%d', M));
    semilogy(snr_smooth, pb, '--', 'Color', colors(i,:), 'LineWidth', 2, 'DisplayName', sprintf('BER (P_b) M=%d', M));
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]);
xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'bold');
ylabel('Error Probability', 'FontWeight', 'bold');
title('Theoretical Symbol Error Rate (SER) vs Bit Error Rate (BER)', 'FontWeight', 'bold');
legend('Location', 'southwest', 'NumColumns', 2);
hold off;

%% --- Final Output Formatting & Export ---
for f = 1:5
    fig = figure(f);
    
    % 1. Force Light Theme
    set(fig, 'Color', 'w');
    ax = gca(fig);
    set(ax, 'Color', 'w');
    
    % 2. Force All Text and Lines to Black
    set(ax, 'XColor', 'k', 'YColor', 'k');
    set(ax, 'GridColor', 'k', 'GridAlpha', 0.15);
    
    ax.Title.Color = 'k';
    ax.XLabel.Color = 'k';
    ax.YLabel.Color = 'k';
    
    leg = findobj(fig, 'Type', 'Legend');
    if ~isempty(leg)
        set(leg, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');
    end
    
    % 3. Fix the Toolbar Warning
    if ~isempty(ax.Toolbar)
        ax.Toolbar.Visible = 'off';
    end
    
    drawnow; 
end

% 4. Export as Vector PDFs
exportgraphics(figure(1), 'Fig1_BER_vs_SNR_Rectangular.pdf', 'ContentType', 'vector', 'BackgroundColor', 'w');
exportgraphics(figure(2), 'Fig2_BER_vs_SNR_RRC.pdf', 'ContentType', 'vector', 'BackgroundColor', 'w');
exportgraphics(figure(3), 'Fig3_Pulse_Shape_Comparison.pdf', 'ContentType', 'vector', 'BackgroundColor', 'w');
exportgraphics(figure(4), 'Fig4_System_Degradation_BER_vs_M.pdf', 'ContentType', 'vector', 'BackgroundColor', 'w');
exportgraphics(figure(5), 'Fig5_Theoretical_SER_vs_BER.pdf', 'ContentType', 'vector', 'BackgroundColor', 'w');

disp('Export complete!');