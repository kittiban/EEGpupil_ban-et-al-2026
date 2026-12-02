%% Cluster-based permutation comparing pupil repsonses for + & - trials

clear all
close all

load(['all_pupildata_MGP_eye0_rmvblinks1_mean1_prepost-500-3000ms.mat']);

NEG = pupil_er{4}(neg_fbk{4},:);
figure; plot(NEG)
POS = pupil_er{4}(pos_fbk{4},:);
figure; plot(POS)

% permutation test 
[clusters, p_vals, tsums, permutationDistribution] = ...
    permutest(pupil_er_n', pupil_er_p', true, 0.05, 1000, true)

tdur(clusters{1}) % 225 - 3000 ms, p < 0.001

pp = mean(pupil_er_p); pn = mean(pupil_er_n);
sp = std(pupil_er_p)/sqrt(48); sn = std(pupil_er_n)/sqrt(48);
X = table(pp', pn', sp', sn', ...
    'VariableNames', [{'mean_pos'}, {'mean_neg'},{'se_pos'}, {'se_neg'}])
writetable(X, 'pupil_data.csv')

figure
plot(tdur,p);
set(gca, 'fontsize', 14)
xlabel('Feedback locked time (s)', 'fontsize', 20)
ylabel('Significance level (p-value)', 'fontsize', 20), hold on, 
yline(0.05, 'r:')
title('T-test Contrasting Neg & Pos Pupil Responses (n=48)')
saveas(gcf, ['/Volumes/Project0270/Analysis/Pupil output/', 'n48_pupil_t-test.png'])

%%%%%%%%%%%%%%%%%%%%%%%
% average pupil response
%%%%%%%%%%%%%%%%%%%%%%%

% parameters
tbase_ms = 500;     % time for baseline correction in ms (relative to outcome time)
tpost_ms = 3000;    % time to consider after outcome onset in ms

% figure
figure
plot(tdur,mean(pupil_er_p,1),'r','linewidth',2); hold on;
plot(tdur,mean(pupil_er_n,1),'b','linewidth',2);
legend('Positive Feedback', 'Negative Feedback')
set(gca, 'fontsize', 16, 'Xlim', [-tbase_ms./1000 tpost_ms./1000])
xlabel('Feedback locked time (s)', 'fontsize', 20)
ylabel('Pupil diameter (z-scored)', 'fontsize', 20)
title('Population pupil response (n=48)')


%% Average accuracy & RT per condition (+/- feedback)
clear all 
close all

load(['allevents']);

for sidx = 1:48
    pos_idx = find(events(sidx).outcm == 1);
    neg_idx = find(events(sidx).outcm == 0);
    
    pos_trials = events(sidx).acc(pos_idx);
    neg_trials = events(sidx).acc(neg_idx);
    
    % RTs
    RTs_pos(:, sidx) = mean(events(sidx).rts(pos_idx));
    RTs_neg(:, sidx) = mean(events(sidx).rts(neg_idx));
    
    % accuracy
    acc_pos(:, sidx) = length(find(pos_trials == 1)) / length(pos_trials);
    acc_neg(:, sidx) = length(find(neg_trials == 1)) / length(neg_trials);
    
    % delta RTs
    delta_RTs = events(sidx).rts(2:end) - events(sidx).rts(1:end-1);
    if events(sidx).outcm(end) == 1
        pos_idx(end) = []; 
    else 
        neg_idx(end) = []; 
    end 
    
    deltaRTs_pos(:, sidx) = mean(delta_RTs(pos_idx)); 
    deltaRTs_neg(:, sidx) = mean(delta_RTs(neg_idx)); 
    
    reversals(:, sidx) = length(events(sidx).revsl);
    pos_outcm(:, sidx) = length(pos_idx);
    neg_outcm(:, sidx) = length(neg_idx);
    acc(:, sidx) = mean(events(sidx).acc);
   
    clear pos_idx neg_idx pos_trials neg_trials delta_RTs
end 

mean(pos_outcm)
mean(neg_outcm)
mean(reversals)
std(reversals)

% T-tests 
[h, p, ci, stats] = ttest(acc_pos, acc_neg)
[h, p, ci, stats] = ttest(RTs_pos, RTs_neg)
[h, p, ci, stats] = ttest(deltaRTs_pos, deltaRTs_neg)
[h, p, ci, stats] = ttest(pos_outcm, neg_outcm)


%% Average Pswitch per condition (+/- feedback)
    
for sidx = 1:48
    
    choice = events(sidx).cho;

    neg_idx = find(events(sidx).outcm == 0);
    pos_idx = find(events(sidx).outcm == 1);

    neg_idx = neg_idx(1:end-1); % remove the last trial
    pos_idx = pos_idx(1:end-1); % remove the last trial
    
    next_neg_idx = neg_idx + 1;
    next_pos_idx = pos_idx + 1;
    
    neg_trials = choice(neg_idx);
    pos_trials = choice(pos_idx);
    
    next_neg_trials = choice(next_neg_idx); 
    next_pos_trials = choice(next_pos_idx);
    
    switches_neg = zeros(1, length(neg_trials));
    switches_pos = zeros(1, length(pos_trials));

   
    for i = 1:length(neg_trials)
        if neg_trials(i) ~= next_neg_trials(i)
           switches_neg(:, i) = 1;
        else 
        end
    end
    
    for e = 1:length(pos_trials)
        if pos_trials(e) ~= next_pos_trials(e)
           switches_pos(:, e) = 1;
        else 
        end
    end
    
   % Create a matrix containing all subjects probability of switching following negative outcomes 
   prob_switch_neg = mean(switches_neg); % average the 1s and 0s = probability of switch following negative trials 
   prob_switch_pos = mean(switches_pos); % average the 1s and 0s = probability of switch following negative trials 
   
   all_switches_neg(sidx, :) = prob_switch_neg; 
   all_switches_pos(sidx, :) = prob_switch_pos; 

   clear choice pos_idx neg_idx next_pos_idx next_neg_idx neg_trials pos_trials next_neg_trials next_pos_trials
   clear switches_neg switches_pos prob_switch_neg prob_switch_pos
end 

% t-test
[h, p, ci, stats] = ttest(all_switches_neg, all_switches_pos)

%% Value updating per condition (+/- feedback)

load(['RLdyna_model'])

for sidx = 1:48
    neg_idx = find(events(sidx).outcm == 0);  
    pos_idx = find(events(sidx).outcm == 1); 
    
    if events(sidx).outcm(end) == 1
        pos_idx(end) = [];
    else 
        neg_idx(end) = [];
    end 
    
    value = model(sidx).V;
    choice = events(sidx).cho(1:end-1); 
    
    for i = 1:length(choice)
    symbol = choice(i);
    value_t0 = value(i, symbol); % value assigned to symbol during the negative outcome trial
    value_t1= value(i+1, symbol); % value assigned to symbol following negative outcome trial
    diff(:,i) = value_t1 - value_t0; % to see how the value of the symbol is updated after a negative outcome
    clear symbol value_t0 value_t1
    end 
    
    Vupd_pos(:, sidx) = mean(diff(pos_idx));
    Vupd_neg(:, sidx) = mean(diff(neg_idx));
    
    clear neg_idx pos_idx value choice diff 
end 

% T-test
[h, p, ci, stats] = ttest(Vupd_pos, Vupd_neg)
bendcorr(Vupd_pos, Vupd_neg)

%% create data for R for plotting 
X = table([1:48]', acc_pos', acc_neg', RTs_pos', RTs_neg', deltaRTs_pos', deltaRTs_neg', ...
    all_switches_pos*100, all_switches_neg*100, Vupd_pos', Vupd_neg', 'VariableNames', ...
    [{'subj'}, {'acc_pos'}, {'acc_neg'}, {'RT_pos'}, {'RT_neg'}, {'deltaRT_pos'}, {'deltaRT_neg'}, ...
    {'switches_pos'}, {'switches_neg'}, {'Vupd_pos'}, {'Vupd_neg'}])
writetable(X, 'data_for_raincloud.csv')

%% RTs after positive/negative feedback
clear all 
close all

load(['allevents']);

for sidx = 1:48
    pos_idx = find(events(sidx).outcm == 1);
    neg_idx = find(events(sidx).outcm == 0);
    
    if pos_idx(end) == length(events(sidx).outcm)
        pos_idx(end) = []; 
    else 
        neg_idx(end) = []; 
    end 

    % RTs
    RTs_pos(:, sidx) = mean(events(sidx).rts(pos_idx+1));
    RTs_neg(:, sidx) = mean(events(sidx).rts(neg_idx+1));
   
    clear pos_idx neg_idx 
end 

mean(RTs_pos), std(RTs_pos) % M = 614.86 ms, SD = 81.80 ms
mean(RTs_neg), std(RTs_neg) % M = 615.76 ms, SD = 91.66 ms

% T-tests 
[h, p, ci, stats] = ttest(RTs_pos, RTs_neg) % p = 0.85
