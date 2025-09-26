clear all; clc

%% Analyse data
Programmer = (1:10)'; 
IDE_A = [104, 110, 159, 168, 120, 174, 111, 86.1, 137, 175]'; 
IDE_B = [71.3, 102, 178, 153, 150, 151, 94.9, 105, 115, 124]'; 

% Store in table
T = table(Programmer, IDE_A, IDE_B);

% === Descriptive Statistics ===
fprintf('IDE-A: mean=%.2f, median=%.2f, std=%.2f\n', mean(IDE_A), median(IDE_A), std(IDE_A));
fprintf('IDE-B: mean=%.2f, median=%.2f, std=%.2f\n', mean(IDE_B), median(IDE_B), std(IDE_B));

%% === Boxplot Comparison with Colors ===
figure;
h = boxplot([IDE_A IDE_B], {'IDE-A','IDE-B'}, 'Colors', 'k');

% Define colors for each box (RGB)
colors = [0 0.4470 0.7410;  % blue for IDE-A
          0.8500 0.3250 0.0980]; % orange for IDE-B

% Change box colors
boxes = findobj(h, 'Tag', 'Box');
for j=1:length(boxes)
    patch(get(boxes(j),'XData'), get(boxes(j),'YData'), colors(j,:), 'FaceAlpha',0.5);
end

title('Efficiency Comparison by IDE');
ylabel('Time (in minutes) spent for development');

%% === Histograms ===
figure;
subplot(1,2,1);
histogram(IDE_A, 'BinWidth', 4);
title('Histogram - IDE-A');
xlabel('Time (in minutes)'); ylabel('Frequency');
ylim([0 3]); 
xlim([0 250])

subplot(1,2,2);
histogram(IDE_B, 'BinWidth', 4);
title('Histogram - IDE-B');
xlabel('Time (in minutes)'); ylabel('Frequency');
ylim([0 3]); 
xlim([0 250])


%% === Scatter Plot (Paired Data) ===
figure;
scatter(IDE_A, IDE_B, 70, 'filled');
hold on;
plot([min([IDE_A;IDE_B]) max([IDE_A;IDE_B])], [min([IDE_A;IDE_B]) max([IDE_A;IDE_B])], 'r--');
xlabel('Time (in minutes) with IDE-A');
ylabel('Time (in minutes) with IDE-B');
title('Time to develop programs: IDE-A vs IDE-B');
grid on;


figure;
subplot(1,2,1);
qqplot(IDE_A);
title('Q-Q Plot - IDE-A');
xlabel('Theoretical Quantiles (Normal Distribution)');
ylabel('Sample Quantiles');

subplot(1,2,2);
qqplot(IDE_B);
title('Q-Q Plot - IDE-B');
xlabel('Theoretical Quantiles (Normal Distribution)');
ylabel('Sample Quantiles');

%% Shapiro–Wilk test for IDE-A
[hA, pA, W_A] = swtest(IDE_A, 0.05); % 0.05 significance level
if hA == 0
    fprintf('IDE-A: Shapiro-Wilk test -> Data samples follow normality (p=%.4f)\n', pA);
else
    fprintf('IDE-A: Shapiro-Wilk test -> Reject normality (p=%.4f)\n', pA);
end

%% Shapiro–Wilk test for IDE-B
[hB, pB, W_B] = swtest(IDE_B, 0.05);
if hB == 0
    fprintf('IDE-B: Shapiro-Wilk test -> Data samples follow normality (p=%.4f)\n', pB);
else
    fprintf('IDE-B: Shapiro-Wilk test -> Reject normality (p=%.4f)\n', pB);
end


%% F-test for Equality of Variances ===
% H0: Variances are equal
% H1: Variances are not equal

[h_var, p_var, ci_var, stats_var] = vartest2(IDE_A, IDE_B, 'Alpha', 0.05);

if h_var == 0
    fprintf('F-test: Fail to reject equal variances assumption (p=%.4f)\n', p_var);
else
    fprintf('F-test: Reject equal variances assumption (p=%.4f)\n', p_var);
end

% Display test statistic
fprintf('F statistic = %.4f, df1 = %d, df2 = %d\n', stats_var.fstat, stats_var.df1, stats_var.df2);


%% Paired t-test (since same programmers used both IDEs)
% H0: mean(IDE_A - IDE_B) = 0 (no difference)
% H1: mean(IDE_A - IDE_B) ~= 0 (there is a difference)
[h_t, p_t, ci_t, stats_t] = ttest(IDE_A, IDE_B, 'Alpha', 0.05);

fprintf('\nPaired t-test result:\n');


if h_t == 0
    fprintf('Fail to reject H0 (p=%.4f): No significant difference between IDE-A and IDE-B\n', p_t);
else
    fprintf('Reject H0 (p=%.4f): Significant difference between IDE-A and IDE-B\n', p_t);
end
fprintf('t-statistic = %.4f, CI = [%.2f, %.2f]\n', stats_t.tstat, ci_t(1), ci_t(2));

%% 4. Interpretation
if h_t == 1
    fprintf('\nInterpretation: Programmers perform significantly differently on IDE-A vs IDE-B.\n');
    fprintf('This implies the choice of IDE affects efficiency (time spent).\n');
else
    fprintf('\nInterpretation: No significant difference in efficiency between IDE-A and IDE-B.\n');
    fprintf('This suggests the IDE choice may not impact programmer performance significantly.\n');
end

