%% Predicting Vupd with early+, early-, late+, late- /early & late / postive & negative 

clear all 
close all

tdur = 3000;
fs = 40;

txt_path = '';
model_path = [''];
events_path = [''];

load([model_path, 'RLdyna_model']);
load([events_path, 'allevents']);
load([events_path, 'ALL_peak_latencies_nobaseline_corr']);
load([events_path, 'allYs_nobaseline_corr']);

% participants
 subj_id = [{}];

for sidx = 1:length(subj_id)
     
    fprintf('Processing subject: %s\n', subj_id{sidx})
  
    % Create the dependent variable Vupd (ignore the last trial - no more updating)
    value = model(sidx).V;
    choice = events(sidx).cho;
    value_t0 = value(1:end-1,:); % value assigned to both symbols in each trial
    value_t1 = value(2:end,:);
    choice = choice(1:end-1); % symbol chosen
    
    for i = 1:length(choice)
    symbol = choice(i);
    t0 = value_t0(i, symbol); % value assigned to symbol at t0
    t1= value_t1(i, symbol); % value assigned to symbol at t1
    Vupd(:,i) = t1 - t0; % how the value of the symbol is updated 
    clear symbol t0 t1
    end 

    all_Vupd(sidx, :) = mean(abs(Vupd)); % Average absolute difference between t1 and t0 per subject
   
    % Create predictors (early+, early-, late+, late-)
    Ye = allYs(sidx).YY(tE_idx(sidx),:);
    Yl = allYs(sidx).YY(tL_idx(sidx),:);
    
    Ye_pos = allYs(sidx).YYpos(tE_idx(sidx),:);
    Ye_neg = allYs(sidx).YYneg(tE_idx(sidx),:);
    Yl_pos = allYs(sidx).YYpos(tL_idx(sidx),:);
    Yl_neg = allYs(sidx).YYneg(tL_idx(sidx),:);
  
    % Initialise a vector of 0s that is the same length as Vupd (for all 4 predictors)
    % Create another unmodulated predictor at the time of feedback to absorb any unspecific effects related to the presentation of the feedback (a predictor similar to the decision one which includes all trials (both positive and negative) and has amplitudes all 1?s (but onset times corresponding to the time of feedback))
    early_pos_pred =  zeros(size(Vupd));
    early_neg_pred =  zeros(size(Vupd));
    late_pos_pred =  zeros(size(Vupd));
    late_neg_pred =  zeros(size(Vupd));

    % Index the vector of 0s with the feedback onset times 
    % & set the amplitude of that trial to the Y value in the file for all the trials
    pos_idx = find(events(sidx).outcm == 1); % index of positive trials
    neg_idx = find(events(sidx).outcm == 0);
    
    if events(sidx).outcm(end) == 1 % to see whether to ecxclude the last +/- trial
        pos_idx = pos_idx(1:end-1);
        Ye_pos = Ye_pos(1:end-1);
        Yl_pos = Yl_pos(1:end-1);
    else
        neg_idx = neg_idx(1:end-1);
        Ye_neg = Ye_neg(1:end-1);
        Yl_neg = Yl_neg(1:end-1);
    end

    early_pos_pred(pos_idx) = Ye_pos;
    early_neg_pred(neg_idx) = Ye_neg;
    late_pos_pred(pos_idx) = Yl_pos;
    late_neg_pred(neg_idx) = Yl_neg;
   
    
    preds4 = [early_pos_pred' early_neg_pred' late_pos_pred' late_neg_pred']'; 
    
    % Run robustfit.m (returns the coefficients for variables - 1st value constant + 4 (for each of the predictors))
    [betas, stats]  = robustfit(preds4', Vupd);

    model_4pred(sidx,:) = betas; 
    p_vals(sidx,:) = stats.p;
    meanError(sidx,:) = stats.ols_s; 
  

   clear value good_trials pos_idx neg_idx early_pos early_neg late_pos late_neg early_pos_pred early_neg_pred late_pos_pred late_neg_pred value_t0 value_t1 choice Vupd preds4
end


% check p-values from robustfit
mean(p_vals) 

% 4pred
% Run t-tests on all predictor coeefficients to see if they are significantly different than 0
% 0: H of mean=0 cannot be rejected -> no significance, 1 -> significance
[h1,p1, ci, stats] = ttest(model_4pred(:,2)) % early+
[h2,p2, ci, stats] = ttest(model_4pred(:,3)) % early-
[h3,p3, ci, stats] = ttest(model_4pred(:,4)) % late+
[h4,p4, ci, stats] = ttest(model_4pred(:,5)) % late-

vUpd_glm =  model_4pred;
%% predict deltaRT = RT(t+1) - RT(t)
clear all 
close all

zscoring = 1; % 1: zscore RTs, 0: normal RTs

tdur = 3000;
fs = 40;

txt_path = '';
model_path = [''];
events_path = [''];

load([model_path, 'RLdyna_model']);
load([events_path, 'allevents']);
load([events_path, 'allYs_nobaseline_corr']);
load([events_path, 'ALL_peak_latencies_nobaseline_corr']);

% participants
subj_id = [{''}];

RT_change = [];

for sidx = 1:length(subj_id)
     
    fprintf('Processing subject: %s\n', subj_id{sidx})
    
    Ye = allYs(sidx).YY(tE_idx(sidx),:);
    Yl = allYs(sidx).YY(tL_idx(sidx),:);
    
    Ye_pos = allYs(sidx).YYpos(tE_idx(sidx),:);
    Ye_neg = allYs(sidx).YYneg(tE_idx(sidx),:);
    Yl_pos = allYs(sidx).YYpos(tL_idx(sidx),:);
    Yl_neg = allYs(sidx).YYneg(tL_idx(sidx),:);
            
    if zscoring 
       temp_RT = zscore(events(sidx).rts);
    else 
       temp_RT = events(sidx).rts;
    end     
    

    if events(sidx).outcm(end) == 1
        Ye_pos = Ye_pos(1:end-1);
        Yl_pos = Yl_pos(1:end-1);
    else 
        Ye_neg = Ye_neg(1:end-1);
        Yl_neg = Yl_neg(1:end-1);
    end

  
    % Initialise a vector of 0s that is the same length as Vupd (for all 4 predictors)
    % Create another unmodulated predictor at the time of feedback to absorb any unspecific effects related to the presentation of the feedback (a predictor similar to the decision one which includes all trials (both positive and negative) and has amplitudes all 1?s (but onset times corresponding to the time of feedback))
    early_pos_pred = zeros(size(delta_RT));
    early_neg_pred =  zeros(size(delta_RT));
    late_pos_pred =  zeros(size(delta_RT));
    late_neg_pred =  zeros(size(delta_RT));
    
    early_pos_pred(pos_idx) = Ye_pos;
    early_neg_pred(neg_idx) = Ye_neg;
    late_pos_pred(pos_idx) = Yl_pos;
    late_neg_pred(neg_idx) = Yl_neg;
    
    preds = [early_pos_pred; early_neg_pred; late_pos_pred; late_neg_pred]'; 
   
    % Run robustfit.m (returns the coefficients for variables - 1st value constant + 4 (for each of the predictors))
    [betas, stats]  = robustfit(preds, delta_RT);
    
    glm(sidx,:) = betas; 
    p_vals(sidx,:) = stats.p;
    meanError(sidx,:) = stats.ols_s; 
 
    
    clear delta_RT pos_idx neg_idx early_pos_pred early_neg_pred late_pos_pred late_neg_pred preds mean_all betas stats
end

% Run t-tests on all predictor coeefficients to see if they are significantly different than 0
% 0: H of mean=0 cannot be rejected -> no significance, 1 -> significance
[h1,p1,c,t] = ttest(glm(:,2)) % early+
[h2,p2,c,t] = ttest(glm(:,3)) % early-
[h3,p3,c,t] = ttest(glm(:,4)) % late+
[h4,p4,c,t] = ttest(glm(:,5)) % late-

dRT_glm = glm;

%% Logistic GLM to predict Pswitch from early / late predictors
clear all 
close all


tdur = 3000;
fs = 40;

txt_path = '';
model_path = [''];
events_path = [''];


load([model_path, 'RLdyna_model']);
load([events_path, 'allevents']);
load([events_path, 'ALL_peak_latencies_nobaseline_corr']);
load([events_path, 'allYs_nobaseline_corr']);
  
 % participant IDs
 subj_id = [{}];

for sidx = 1:length(subj_id)
     
   fprintf('Processing subject: %s\n', subj_id{sidx})
    
   % identify switches from 1 symbol to the other for negative trials only 
   choice_t0 = events(sidx).cho(1:end-1);
   choice_t1 = events(sidx).cho(2:end);
   
   % Create a vector indicating whether subjects switched symbols or not following a negative outcome
   % switch: 1, stay: 0 
   switches = zeros(1, length(choice_t0));
   
   for i = 1:length(switches)
       if choice_t0(i) ~= choice_t1(i)
           switches(:, i) = 1;
       else 
       end
   end
   
   % Create predictors (early+, early-, late+, late-)
    Ye = allYs(sidx).YY(tE_idx(sidx),:);
    Yl = allYs(sidx).YY(tL_idx(sidx),:);
    
    Ye_pos = allYs(sidx).YYpos(tE_idx(sidx),:);
    Ye_neg = allYs(sidx).YYneg(tE_idx(sidx),:);
    Yl_pos = allYs(sidx).YYpos(tL_idx(sidx),:);
    Yl_neg = allYs(sidx).YYneg(tL_idx(sidx),:);
  
    % Initialise a vector of 0s that is the same length as Pswitch (for all 4 predictors)
    % Create another unmodulated predictor at the time of feedback to absorb any unspecific effects related to the presentation of the feedback (a predictor similar to the decision one which includes all trials (both positive and negative) and has amplitudes all 1?s (but onset times corresponding to the time of feedback))
    early_pos_pred =  zeros(size(switches));
    early_neg_pred =  zeros(size(switches));
    late_pos_pred =  zeros(size(switches));
    late_neg_pred =  zeros(size(switches));

    pos_idx = find(events(sidx).outcm == 1); % index of positive trials
    neg_idx = find(events(sidx).outcm == 0);
   
    if events(sidx).outcm(end) == 1 % to see whether to ecxclude the last +/- trial
        pos_idx = pos_idx(1:end-1);
        Ye_pos = Ye_pos(1:end-1);
        Yl_pos = Yl_pos(1:end-1);
    else
        neg_idx = neg_idx(1:end-1);
        Ye_neg = Ye_neg(1:end-1);
        Yl_neg = Yl_neg(1:end-1);
    end

    early_pos_pred(pos_idx) = Ye_pos;
    early_neg_pred(neg_idx) = Ye_neg;
    late_pos_pred(pos_idx) = Yl_pos;
    late_neg_pred(neg_idx) = Yl_neg;
 
    
   % Create only 2 predictors: early & late
   early_pred = early_pos_pred;
   early_pred(neg_idx) = early_neg_pred(neg_idx);
   late_pred = late_pos_pred;
   late_pred(neg_idx) = late_neg_pred(neg_idx);
   preds4 = [early_pos_pred' early_neg_pred' late_pos_pred' late_neg_pred']; 

   % fit model
   [betas, devs, stats]  = glmfit(preds4, switches', 'binomial', 'link', 'probit');
   
   glm4(sidx,:) = betas;
   p_vals(sidx,:) = stats.p;
   
   clear choice_t0 choice_t1 switches early_pos_pred early_neg_pred late_pos_pred late_neg_pred early_pred late_pred preds
   clear EN_pred EL_pred switches2 preds2 EP_pred LP_pred switches3 preds3 Ye Yl Ye_pos Ye_neg Yl_pos Yl_neg preds4 betas devs stats
end 

% All trials & 4 preds 
[h1,p1,c,t] = ttest(glm4(:,2)) % early pos
[h2,p2,c,t] = ttest(glm4(:,3)) % early neg
[h3,p3,c,t] = ttest(glm4(:,4)) % late pos
[h4,p4,c,t] = ttest(glm4(:,5)) % late neg

switches_glm =  glm4;

%% Predicting exploration 
% i.e., choosing the option with the lower reward valu

clear all 
close all

model_path = '';
events_path = '';

load([model_path, 'RLdyna_model']);
load([events_path, 'allevents']);
load([events_path, 'ALL_peak_latencies_nobaseline_corr']);
load([events_path, 'allYs_nobaseline_corr']);
  
% participants IDs
subj_id = [{}];

for sidx = 1:length(subj_id)
   fprintf('Processing subject: %s\n', subj_id{sidx})
    
    info_seek = zeros(1, length(events(sidx).outcm)-1);
    
    % higher value option:1, choosing option 2
    higher1 = find(model(sidx).V(:,1) > model(sidx).V(:,2));
    choose2 = find(events(sidx).cho == 2);
    info_seek(intersect(higher1, choose2)) = 1;
    
    % higher value option:2, choosing option 1
    higher2 = find(model(sidx).V(:,2) > model(sidx).V(:,1));
    choose1 = find(events(sidx).cho == 1);
    info_seek(intersect(higher2, choose1)) = 1;
    
   % Create predictors (early+, early-, late+, late-)
    Ye = allYs(sidx).YY(tE_idx(sidx),:);
    Yl = allYs(sidx).YY(tL_idx(sidx),:);
    
    Ye_pos = allYs(sidx).YYpos(tE_idx(sidx),:);
    Ye_neg = allYs(sidx).YYneg(tE_idx(sidx),:);
    Yl_pos = allYs(sidx).YYpos(tL_idx(sidx),:);
    Yl_neg = allYs(sidx).YYneg(tL_idx(sidx),:);
    
    % Initialise a vector of 0s that is the same length as Pswitch (for all 4 predictors)
    % Create another unmodulated predictor at the time of feedback to absorb any unspecific effects related to the presentation of the feedback (a predictor similar to the decision one which includes all trials (both positive and negative) and has amplitudes all 1?s (but onset times corresponding to the time of feedback))
    early_pos_pred =  zeros(size(info_seek));
    early_neg_pred =  zeros(size(info_seek));
    late_pos_pred =  zeros(size(info_seek));
    late_neg_pred =  zeros(size(info_seek));
    
    pos_idx = find(events(sidx).outcm == 1); % index of positive trials
    neg_idx = find(events(sidx).outcm == 0);
   
    if events(sidx).outcm(end) == 1 % to see whether to ecxclude the last +/- trial
        pos_idx = pos_idx(1:end-1);
        Ye_pos = Ye_pos(1:end-1);
        Yl_pos = Yl_pos(1:end-1);
    else
        neg_idx = neg_idx(1:end-1);
        Ye_neg = Ye_neg(1:end-1);
        Yl_neg = Yl_neg(1:end-1);
    end

    early_pos_pred(pos_idx) = Ye_pos;
    early_neg_pred(neg_idx) = Ye_neg;
    late_pos_pred(pos_idx) = Yl_pos;
    late_neg_pred(neg_idx) = Yl_neg;
   
   % All trials & 4 predictors
   preds = [early_pos_pred; early_neg_pred; late_pos_pred; late_neg_pred]; 
   [betas, devs, stats]  = glmfit(preds', info_seek', 'binomial', 'link', 'probit');
      
   glm4(sidx,:) = betas;
   p_vals(sidx,:) = stats.p;
   
   clear info_seek higher1 higher2 choose1 choose2
   clear early_pos_pred early_neg_pred late_pos_pred late_neg_pred 
   clear Ye Yl Ye_pos Ye_neg Yl_pos Yl_neg preds4 betas devs stats
end 

mean(glm4)
mean(p_vals)

% All trials & 4 preds 
[h1,p1,x, t] = ttest(glm4(:,2)) % early pos, p < 0.001 ***
[h2,p2,x, t] = ttest(glm4(:,3)) % early neg, p = 0.30
[h3,p3,x t,] = ttest(glm4(:,4)) % late pos, p < 0.001 ***
[h4,p4, x ,t] = ttest(glm4(:,5)) % late neg, p = 0.01 *

explore_glm =  glm4;

%% Visualise betas from the 4 GLMs reported in supplementary 
betas_switch = load('switches_glm')
betas_switch = betas_switch.glm4;

betas_explore = load('explore_glm')
betas_explore = betas_explore.glm4;

betas_Vupd = load('Vupd_glm')
betas_Vupd = betas_Vupd.model_4pred;

betas_dRT = load('deltaRT')
betas_dRT = betas_dRT.glm;

writetable(table(betas_switch), 'betas_switch_robust.csv')
writetable(table(betas_explore), 'betas_explore_robust.csv')
writetable(table(betas_dRT), 'betas_deltaRT_robust.csv')
writetable(table(betas_Vupd), 'betas_Vupd_robust.csv')

