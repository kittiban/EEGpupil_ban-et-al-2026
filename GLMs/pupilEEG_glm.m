clear all 
close all

tdur = 3000;
fs = 40;

pupil_filepath = [''];
txt_filepath = '';
irf_filepath = [''];

% Load in IRFs
load([irf_filepath, 'correct_IRFs_outliers_rmvd']);

% participants IDs
 subj_id = [{}];

% regessor file names
predictors = [{'_early+_new.txt', '_early-_new.txt', '_late+_new.txt', '_late-_new.txt', '_surp_new.txt', '_tstim_new.txt' '_tfdbk_new.txt', '_tresp_new.txt'}]; 


for sidx = 1:length(subj_id)
     
    fprintf('Processing subject: %s\n', subj_id{sidx})
    
    % Load in pupil data
    pupil_filename = [subj_id{sidx} '_gazedata_all_eye0_rmvblinks1.mat'];
    load([pupil_filepath, pupil_filename]);
    
    % Load in predictors (early+, early-, late+, late-, onset/decision, feedback)
    early_pos = load([txt_filepath, subj_id{sidx} predictors{1}]);
    early_neg = load([txt_filepath, subj_id{sidx} predictors{2}]);
    late_pos = load([txt_filepath, subj_id{sidx} predictors{3}]);
    late_neg = load([txt_filepath, subj_id{sidx} predictors{4}]);
    surprise = load([txt_filepath, subj_id{sidx} predictors{5}]);
    tstim = load([txt_filepath, subj_id{sidx} predictors{6}]);
    feedback = load([txt_filepath, subj_id{sidx} predictors{7}]);
    tresp = load([txt_filepath, subj_id{sidx} predictors{8}]);

    % Initialise a vector of 0s that is the same length as the pupil data (for all 4 predictors)
    % Create another unmodulated predictor at the time of feedback to absorb any unspecific effects related to the presentation of the feedback (a predictor similar to the decision one which includes all trials (both positive and negative) and has amplitudes all 1?s (but onset times corresponding to the time of feedback))
    early_pos_pred =  zeros(size(pupil_glm.dat));
    early_neg_pred =  zeros(size(pupil_glm.dat));
    late_pos_pred =  zeros(size(pupil_glm.dat));
    late_neg_pred =  zeros(size(pupil_glm.dat));
    tstim_pred = zeros(size(pupil_glm.dat));
    feedback_pred = zeros(size(pupil_glm.dat));
    surprise_pred = zeros(size(pupil_glm.dat));
    tresp_pred = zeros(size(pupil_glm.dat));

    % Index the vector of 0s with the feedback onset times 
    % & set the amplitude of that trial to the Y value in the file for all the trials
    
    early_pos_pred(early_pos(:,1)) = early_pos(:, 3);
    early_neg_pred(early_neg(:,1)) = early_neg(:, 3);
    late_pos_pred(late_pos(:,1)) = late_pos(:, 3);
    late_neg_pred(late_neg(:,1)) = late_neg(:, 3);
    surprise_pred(surprise(:,1)) = surprise(:,3);
    tstim_pred(tstim(:,1)) = tstim(:, 3);
    feedback_pred(feedback(:,1)) = feedback(:, 3); 
    tresp_pred(tresp(:,1)) = tresp(:,3);

    % Run convolution on each predictor separately with the IRFs ( conv2() function for for a matrix of multiple predictors)
    % & inspect it plotting original x1 and superimpose the convolved one
    % full time of predictors & IRFs
    [t, h] = pupil_IRF(irf_new(sidx).w, irf_new(sidx).tmax, irf_new(sidx).dip, tdur, fs);
    X = [early_pos_pred' early_neg_pred' late_pos_pred' late_neg_pred' surprise_pred' tstim_pred' feedback_pred' tresp_pred'];
    conv_all = conv2(X', h);
    conv_all = conv_all(:,1:length(pupil_glm.dat));

   % fit model 
   [betas, stats]  = robustfit(conv_all', pupil_glm.dat);
   model(sidx,:) = betas; 
   p_vals(sidx,:) = stats.p;
   
   % calculate the root mean squared error (RMSE) of residuals
   RMSE(sidx) = sqrt(mean(stats.resid .^ 2));

   % calculate AIC
   sigma_robust = stats.s;
   residuals = stats.resid;
   n = length(betas) + 1;
   k = length(pupil_glm.dat);
   logLik = -n/2 * log(2 * pi) - n * log(sigma_robust) - sum(residuals.^2) / (2 * sigma_robust^2);
   aic_full(sidx) = 2*k - 2*logLik;
   
 
   clear conv_all decision_pred early_neg early_neg_pred early_pos early_pos_pred h late_neg late_neg_pred stats betas
   clear late_pos late_pos_pred mean_all onset pupil_glmt X feedback feedback_pred surprise_PEs surprise_PEs_pred tresp tresp_pred tstim tstim_pre
end

% root mean squared error (RMSE) of residuals
mean(RMSE) 

% AIC
round(mean(aic_full))

save('model_subj48', 'model');

% GLM p-values for betas
mean(p_vals)

% Run t-tests on all 5 predictor coeefficients to see if they are significantly different than 0
% 0: H of mean=0 cannot be rejected -> no significance, 1 -> significance
[h1,p1,c, t] = ttest(model(:,2)) % early+
[h2,p2,c, t] = ttest(model(:,3)) % early-  
[h3,p3,c, t] = ttest(model(:,4)) % late+  
[h4,p4,c, t] = ttest(model(:,5)) % late-  
[h5,p5,c, t] = ttest(model(:,6)) % surprise
[h6,p6,c, t] = ttest(model(:,7)) % tstim
[h7,p7,c, t] = ttest(model(:,8)) % tfeedback
[h8,p8,c, t] = ttest(model(:,9)) % tresponse


%% Bayesian analysis of regression coefficients
addpath /Volumes/Project0270/Tools/mfiles/Final scripts/tools_matlab/klabhub-bayesFactor-8253c13/
installBayesFactor

[bf10,p] = bf.ttest(model(:,2)) % BF 0.17, p = 0.70
[bf10,p] = bf.ttest(model(:,3)) % BF 1.94, p = 0.022
[bf10,p] = bf.ttest(model(:,4)) % BF 0.17, p = 0.72
[bf10,p] = bf.ttest(model(:,5)) % BF 1.91, p = 0.023


