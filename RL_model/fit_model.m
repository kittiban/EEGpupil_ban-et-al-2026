clear all
close all

% load events file containing behavioural measures for all participants
load('allevents.mat');

% X matrix as N x 4 (N = trials)
% 1st column: Choices for option A
% 2nd column: Choices for option B
% 3rd column: Reward/Feedback Received 
% 4th column: Start of new block

for i=1:length(events)
    
    fprintf('Subject: %s\n', events(i).subid)

    X(:,1) = events(i).cho==1;
    X(:,2) = events(i).cho==2;
    X(:,3) = events(i).outcm;
    X(:,4) = events(i).blk;
    
    [V,pe,pa,pb,alpha,beta,lrate,gamma,peabs,a_t,slope,err,bic] = rl_fits2sym_dyna(X);
    
    model(i).subid = events(i).subid;
    model(i).V = V; % value of each symbol
    model(i).pe = pe; % prediction error 
    model(i).pa = pa;
    model(i).pb = pb;
    model(i).at = a_t; % learning rate
    model(i).lrate = lrate; % first trial's learning-rate
    model(i).alpha = alpha; % indecision-point where p(a) = p(b)
    model(i).beta = beta; % temperature / degree of stochasticity involved in making decisions --> exploration/exploitation parameter
    model(i).gamma = gamma; % the degree to which RPE slope influence the learning rate
    model(i).peabs = peabs; % 
    model(i).slope = slope; % slope of smoothed & unsigned RPE (indepedent of payoffs) --> modulates the learning rate
    model(i).err = err;
    model(i).bic = bic;
    %model(i).nchoid = 
    
    % symbol A
    [pa_sorted idx_sorted] = sort(model(i).pa);
    X_sorted = X(idx_sorted,1);
    
    % symbol B
    [pb_sorted idx_sortedB] = sort(model(i).pb);
    XB_sorted = X(idx_sortedB,2);
    
    edges = [0 .1 .2 .3 .4 .5 .6 .7 .8 .9 1];
    
    % for symbol A
    for ibin = 1:length(edges)-1
        tmpi = find(pa_sorted > edges(ibin) & pa_sorted <= edges(ibin+1));
        if ~isempty(tmpi)
            model_binned(i, ibin) = nanmean(pa_sorted(tmpi));
            behav_binned(i, ibin) = nanmean(X_sorted(tmpi));
        else
            model_binned(i, ibin) = NaN;
            behav_binned(i, ibin) = NaN;
        end
    end
    
    % for symbol B
    for ibin = 1:length(edges)-1
        tmpi = find(pb_sorted > edges(ibin) & pb_sorted <= edges(ibin+1));
        if ~isempty(tmpi)
            model_binnedB(i, ibin) = nanmean(pb_sorted(tmpi));
            behav_binnedB(i, ibin) = nanmean(XB_sorted(tmpi));
        else
            model_binnedB(i, ibin) = NaN;
            behav_binnedB(i, ibin) = NaN;
        end
    end
    
    
    clear X V pe pa pb alpha beta lrate gamma peabs a_t slope err bic pa_sorted X_sorted idx_sorted pb_sorted idx_sortedB XB_sorted

end

fprintf('Plotting quality of fit...\n')

%%%%%%%%%%%%%%%%%
% PLOT MODEL FIT 
%%%%%%%%%%%%%%%%%

colours = [205, 96, 144; 83, 134, 139] ./ 256;
figure, hold on, 

% symbol A
x = nanmean(model_binned,1);
y = nanmean(behav_binned,1);
e = nanstd(behav_binned)./sqrt(length(events));
errorbar(x,y,e,'o', 'color', colours(1,:), 'LineWidth', 1);

P = polyfit(x,y,1);
yfit = P(1)*x+P(2);
plt1 = plot(x,yfit,'-', 'color', colours(1,:), 'LineWidth', 2);
axis([0 1 0 1]);

% symbol B
xB = nanmean(model_binnedB,1);
yB = nanmean(behav_binnedB,1);
eB = nanstd(behav_binnedB)./sqrt(length(events));
errorbar(xB,yB,eB,'o', 'color', colours(2,:), 'LineWidth', 1); hold on

PB = polyfit(xB,yB,1);
yfitB = PB(1)*xB+PB(2);
plt2 = plot(xB,yfitB,'-', 'color', colours(2,:), 'LineWidth', 2);

leglines = [plt1, plt2]; % extract the handles that require legend entries
hleg = legend(leglines, 'Symbol A','Symbol B', 'FontSize', 14, 'Location', 'southEast'); 

xlabel('Probability of Choice (Model)', 'FontSize', 16)
ylabel('Probability of Choice (Behaviour)', 'FontSize', 16)
xticks([0.2:0.2:0.8]), yticks([0.2:0.2:0.8])
title('\rmModel Quality of Fit', 'FontSize', 16); 
hold off, 
saveas(gcf,'RL_modelfit_2symbols.png']);

% permutation correlation between predited choice probability by the model and actual choice probability
[pval, corr_obs, crit_corr] = mult_comp_perm_corr(x', yfit', 5000, 0, 0.05, 'rank', 1010)
[pval, corr_obs, crit_corr] = mult_comp_perm_corr(xB', yfitB', 5000, 0, 0.05, 'rank', 1010)
[pval, corr_obs, crit_corr] = mult_comp_perm_corr(x', y', 5000, 0, 0.05, 'rank', 1010)
[pval, corr_obs, crit_corr] = mult_comp_perm_corr(xB', yB', 5000, 0, 0.05, 'rank', 1010)

fprintf('Saving model results...\n')
save RLdyna_model model

fprintf('Done.\n')






