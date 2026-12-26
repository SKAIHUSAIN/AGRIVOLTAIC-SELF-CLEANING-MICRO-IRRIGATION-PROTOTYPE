% =========================================================================
% RESEARCH PROPOSAL PV: EXPERIMENTALLY CALIBRATED I-V & P-V SIMULATION
% Prototype: 1:12 Scaled Agrivoltaic Miniature PV Panel (26.6 x 17.6 cm)
% Basis: Empirical Mean Voc & Isc from Outdoor Direct-Sunlight Trials
% =========================================================================
clear; clc; close all;

% 1. Define Empirical Mean Inputs from Chapter 3 (Tables 1, 2, and 3)
Conditions = { ...
    'Clean Baseline (15°)',    ...
    'Clean Baseline (20°)',    ...
    'Heavy Dirt (20°)',        ...
    'Post-Mist Cleaned (20°)'  ...
};

Voc_meas = [7.748, 7.654, 6.224, 7.718];   % Measured Mean Voc (V)
Isc_meas = [0.640, 0.684, 0.033, 0.676];   % Measured Mean Isc (A)

% 2. Standard Crystalline-Silicon Ratio Assumptions (No Datasheet Available)
% For miniature c-Si PV modules, typical ratios are Vmp/Voc ≈ 0.78–0.82
% and Imp/Isc ≈ 0.88–0.92 (yielding a  Fill Factor ≈ 0.720).
kv = 0.80;   % Estimated Vmp / Voc ratio
ki = 0.90;   % Estimated Imp / Isc ratio

% Empirical Single-Diode Curve Constants (Dimensionless, from Lab 5 Model)
C2 = (kv - 1) / log(1 - ki);
C1 = (1 - ki) * exp(-kv / C2);

% 3. Pre-allocate Arrays for 4 Operating Conditions (100 Points Each)
nCond = length(Conditions);
V_all = zeros(nCond, 100);
I_all = zeros(nCond, 100);
P_all = zeros(nCond, 100);

Vmp_sim  = zeros(nCond, 1);
Imp_sim  = zeros(nCond, 1);
Pmax_sim = zeros(nCond, 1);
FF_sim   = zeros(nCond, 1);

% 4. Run Single-Diode Curve Sweep for Each Condition
for k = 1:nCond
    Voc = Voc_meas(k);
    Isc = Isc_meas(k);
    Vmp_est = kv * Voc;

    % Generate 100 voltage points (99 evenly spaced + exact estimated Vmp)
    V = linspace(0, Voc, 99);
    V = sort([V, Vmp_est]);

    % Empirical Single-Diode Current & Power Calculation
    I = Isc * (1 - C1 * (exp(V ./ (C2 * Voc)) - 1));
    I(I < 0) = 0;          % Prevent negative current at the tail
    P = V .* I;

    % Store curves
    V_all(k, :) = V;
    I_all(k, :) = I;
    P_all(k, :) = P;

    % Extract Maximum Power Point (MPP) and Fill Factor
    [Pmax_sim(k), max_idx] = max(P);
    Vmp_sim(k) = V(max_idx);
    Imp_sim(k) = I(max_idx);
    FF_sim(k)  = Pmax_sim(k) / (Voc * Isc);
end

% Calculate % Pmax relative to Clean Baseline (20°) (Condition #2)
Pmax_clean20 = Pmax_sim(2);
Pct_vs_Clean20 = (Pmax_sim ./ Pmax_clean20) * 100;

% Calculate Heavy-Dirt Drop and Post-Mist Recovery
Pmax_drop_pct     = ((Pmax_sim(2) - Pmax_sim(3)) / Pmax_sim(2)) * 100;
Pmax_recovery_pct = ((Pmax_sim(4) - Pmax_sim(3)) / Pmax_sim(3)) * 100;

% 5. Display Table 4 Summary in Command Window
Table4_Summary = table( ...
    Conditions', Voc_meas', Isc_meas', ...
    round(Vmp_sim, 3), round(Imp_sim, 3), round(Pmax_sim, 3), ...
    round(FF_sim, 3), round(Pct_vs_Clean20, 2), ...
    'VariableNames', {'Condition', 'Mean_Voc_V', 'Mean_Isc_A', ...
    'Sim_Vmp_V', 'Sim_Imp_A', 'Sim_Pmax_W', 'Fill_Factor', 'Pct_Pmax_vs_Clean20'});

disp('=== TABLE 4: EXPERIMENTALLY CALIBRATED MATLAB PERFORMANCE SUMMARY ===');
disp(Table4_Summary);
fprintf('Heavy Dirt Pmax Drop vs. Clean (20°):      %.2f%%\n', Pmax_drop_pct);
fprintf('Post-Mist Pmax Recovery vs. Heavy Dirt:   +%.2f%%\n', Pmax_recovery_pct);
fprintf('Post-Mist Pmax Restoration vs. Clean (20°): %.2f%%\n\n', Pct_vs_Clean20(4));

% 6. Plot Overlaid I-V and P-V XY Line Graphs
colors     = {'#1F77B4', '#0B3C5D', '#D95319', '#2E7D32'}; % Blue, Navy, Orange-Red, Green
lineStyles = {'--', '-', '-', '-.'};
lineWidths = [1.8, 2.4, 2.2, 2.2];

figure('Name', 'Agrivoltaic PV I-V & P-V Comparison', 'Position', [100, 100, 820, 680]);

% --- Subplot 1: Overlaid I-V Curves ---
subplot(2,1,1);
hold on; grid on;
for k = 1:nCond
    plot(V_all(k,:), I_all(k,:), 'Color', colors{k}, ...
        'LineStyle', lineStyles{k}, 'LineWidth', lineWidths(k), ...
        'DisplayName', sprintf('%s (V_{oc}=%.2fV, I_{sc}=%.3fA)', ...
        Conditions{k}, Voc_meas(k), Isc_meas(k)));
    % Mark MPP on each curve
    plot(Vmp_sim(k), Imp_sim(k), 'o', 'MarkerSize', 7, ...
        'MarkerEdgeColor', 'k', 'MarkerFaceColor', colors{k}, ...
        'HandleVisibility', 'off');
end
title('Experimentally Calibrated I-V Curves (Clean vs. Heavy Dirt vs. Post-Mist)');
xlabel('Voltage (V)');
ylabel('Current (A)');
xlim([0, max(Voc_meas) + 0.5]);
ylim([0, max(Isc_meas) + 0.12]);
legend('Location', 'southwest');

% --- Subplot 2: Overlaid P-V Curves ---
subplot(2,1,2);
hold on; grid on;
for k = 1:nCond
    plot(V_all(k,:), P_all(k,:), 'Color', colors{k}, ...
        'LineStyle', lineStyles{k}, 'LineWidth', lineWidths(k), ...
        'DisplayName', sprintf('%s (P_{max}=%.3f W | %.1f%%)', ...
        Conditions{k}, Pmax_sim(k), Pct_vs_Clean20(k)));
    % Mark Pmax on each curve
    plot(Vmp_sim(k), Pmax_sim(k), 'o', 'MarkerSize', 7, ...
        'MarkerEdgeColor', 'k', 'MarkerFaceColor', colors{k}, ...
        'HandleVisibility', 'off');
end
title('Experimentally Calibrated P-V Curves (Maximum Power Recovery)');
xlabel('Voltage (V)');
ylabel('Power (W)');
xlim([0, max(Voc_meas) + 0.5]);
ylim([0, max(Pmax_sim) + 0.6]);
legend('Location', 'northwest');