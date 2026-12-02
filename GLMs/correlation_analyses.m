clear all
close all

% participant IDs
 subj_id = [{}];

% load betas 
GLM = load('model_subj48');
load('allevents')
load('RLdyna_model.mat')

early_pos_betas = GLM.model(:,2)
early_neg_betas = GLM.model(:,3);
late_pos_betas = GLM.model(:,4); 
late_neg_betas = GLM.model(:,5);

for sidx = 1:length(subj_id)
    accuracy(sidx) = sum(events(sidx).acc) / length(events(sidx).acc);
    prob_diff(sidx) = mean(abs(model(sidx).pa - model(sidx).pb));
    beta(sidx) = model(sidx).beta;

    % higher value option:1, choosing option 2
    higher1 = find(model(sidx).V(:,1) > model(sidx).V(:,2));
    choose2 = find(events(sidx).cho == 2);
    H1CH2 = intersect(higher1, choose2);
    
    % higher value option:2, choosing option 1
    higher2 = find(model(sidx).V(:,2) > model(sidx).V(:,1));
    choose1 = find(events(sidx).cho == 1);
    H2CH1 = intersect(higher2, choose1);
    
    info_seek(sidx) = (length(H1CH2) + length(H2CH1)) / length(events(sidx).cho);
    
    clear higher1 higher2 choose1 choose2 H1CH2 H2CH1
end

%% correlations 
addpath MultipleTestingToolbox

% exploration types
[p, r] = mult_comp_perm_corr(beta', info_seek', 5000, 0, 0.05, 'rank', 0, 1010)
% r = -0.92, p = 0

% accuracy
[p1, r] = mult_comp_perm_corr(early_neg_betas, accuracy', 5000, 0, 0.05, 'rank', 0, 1010)
% r = 0.28, p = 0.038
[p2, r] = mult_comp_perm_corr(late_neg_betas, accuracy', 5000, 0, 0.05, 'rank', 0, 1010)
% r = 0.13, p = 0.39

% exploration
[p3, r] = mult_comp_perm_corr(early_neg_betas, info_seek', 5000, 0, 0.05, 'rank', 0, 1010)
% r = -0.29, p = 0.042
[p4, r] = mult_comp_perm_corr(late_neg_betas, info_seek', 5000, 0, 0.05, 'rank', 0, 1010)
% r = -0.05, p = 0.74

% choice probability difference
[p5, r] = mult_comp_perm_corr(early_neg_betas, prob_diff', 5000, 0, 0.05, 'rank', 0, 1010)
% r = 0.28, p = 0.048
[p6, r] = mult_comp_perm_corr(late_neg_betas, info_seek', 5000, 0, 0.05, 'rank', 0, 1010)
% r = -0.05, p = 0.75

% with family-wise correction
glm_betas = [early_neg_betas, late_neg_betas early_neg_betas, late_neg_betas early_neg_betas, late_neg_betas];
beh_vars = [accuracy' accuracy' info_seek' info_seek' prob_diff' prob_diff'];

[p, r] = mult_comp_perm_corr(glm_betas, beh_vars, 5000, 0, 0.05, 'rank', 0, 1010)


% per behavioural measure
[c_pvalues, c_alpha, h] = fdr_BH([p1 p2], 0.05)
[c_pvalues, c_alpha, h] = fdr_BH([p3 p4], 0.05)
[c_pvalues, c_alpha h] = fdr_BH([p5 p6], 0.05)


%% DDM parameter estimates 
ddm_params = readtable('indi_reg_coefs_HDDM.csv')

v_earlyneg = ddm_params.v_earlyneg;
v_lateneg = ddm_params.v_lateneg;

[p7, r] = mult_comp_perm_corr(early_neg_betas, v_earlyneg, 5000, 0, 0.05, 'rank', 0, 1010)
% r = -0.34, p = 0.022
[p8, r] = mult_comp_perm_corr(late_neg_betas, v_earlyneg, 5000, 0, 0.05, 'rank', 0, 1010)
% r = 0.08, p = 0.60