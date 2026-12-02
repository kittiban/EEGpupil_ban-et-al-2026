clear all
close all

% for visualisation
addpath(genpath('eeglab_lite'))
addpath(genpath('t250'))

% filepaths 
Az_filepath = '';
scalp_filepath = '';

load([Az_filepath, 'Az_group.mat']); % load group Az values from LDA
load([scalp_filepath, 'a_group.mat']); % load group forward maps
load([Az_filepath, 'peak_latencies']); % participnt-specific early (tE) & late (tL) component peak latencies
load('Azsig_group') % load discriminator significance values for all participants
[eloc] = readlocs('passiveCap64.elp', 'filetype', 'besa') % for topographies

% mean early component time
mean(tE)
% mean late component time
mean(tL)

% plot group Az time course with population Az significance
colour = [179, 179, 179] ./ 256; 
figure
plt1 = plot(offset, mean(Az_group,1), 'k-'); hold on
s1 = shadedErrorBar(offset, mean(Az_group,1), std(Az_group) ./ sqrt(size(Az_group, 1)), {'-','color', 'k'}, 1);
yline(mean(Azsig_group), 'k:', 'p = 0.01', 'LabelHorizontalAlignment','left', 'LabelVerticalAlignment','bottom', 'FontSize', 17);
xlabel(['Feedback-Locked Time (ms)'], 'FontSize', 14); 
ylabel(['Discriminator Performance (Az)'], 'FontSize', 14);
ylim([0.48, 0.78]);
yticks([0.5:0.1:0.7]);
set(gca,'box','off');
ax = gca;
ax.FontSize = 17;
title(['\rmEEG Valence Discriminator Performance'], 'FontSize', 17);
hold off;
saveas(gcf, 'Az_group_timecourse.png']);


% or add it manually for color map
addpath(genpath('slanCM'))

A_E=[]; for i=1:size(Az_group,1), A_E=[A_E squeeze(a_norm_group(i,offset==tE(i),:))]; end
A_L=[]; for i=1:size(Az_group,1), A_L=[A_L squeeze(a_norm_group(i,offset==tL(i),:))]; end

figure;
subplot 211; topoplot(nanmean(A_E,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); %title('\rmEarly', 'FontSize', 14)
subplot 212; topoplot(nanmean(A_L,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); %title('\rmLate', 'FontSize', 14)

saveas(gcf, ['component_topographies.png'])


% figure with 5 topoplots
scalp1=[squeeze(a_norm_group(:,28,:))]'; % 170 ms
scalp2 = [squeeze(a_norm_group(:,34,:))]'; % early: 230 ms
scalp3=[squeeze(a_norm_group(:,43,:))]'; % 320 ms
scalp4 = [squeeze(a_norm_group(:,52,:))]'; % late: 410 ms
scalp5=[squeeze(a_norm_group(:,58,:))]'; % 470 ms

figure;
subplot 151; topoplot(nanmean(scalp1,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); 
subplot 152; topoplot(nanmean(scalp2,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); 
subplot 153; topoplot(nanmean(scalp3,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); 
subplot 154; topoplot(nanmean(scalp4,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); 
subplot 155; topoplot(nanmean(scalp5,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); 
saveas(gcf, ['5_topographies.png'])
hold off

%% histogram of tE & tL

col1 = [0.3653 0.2686 0.3867];
col2 = [0.7305, 0.5373, 0.7734];
col3 = [0.25 0.25 0.25];

% RAINCLOUD 2 preds
data_tE{1,1} = tE;

figure, subplot 211
title('\rmEarly Component Onset Times', 'FontSize', 16);
a1 = rm_raincloud(data_tE, col3, 1), hold on,
yticklabels({})
xlabel('Feedback-Locked Time (ms)');
hold off
xlim([100, 700])


data_tL{1,1} = tL;

subplot 212
title('\rmLate Component Onset Times', 'FontSize', 16);
a2 = rm_raincloud(data_tL, col3, 1, 'ks', [25]), hold on,
yticklabels({})
xlabel('Feedback-Locked Time (ms)');
hold off
xlim([100, 700])

saveas(gcf,['/Volumes/Project0270/Analysis/FINAL GRAPHS/', 'onset_raincloud.png'])

% histograms

figure,
subplot 211;
h1 = histogram(tE, 15),
h1(1).FaceColor = col1;
h1(1).EdgeColor = col1;
h1(1).FaceAlpha = 0.6;
xlim([100, 650]), ylim([0, 10]), 
xticks([100:100:600])
xlabel('Feedback-Locked Time (ms)', 'fontsize', 17)
title(['\rmEarly Component Onset Times'], 'fontsize', 17)

subplot 212; 
h2 = histogram(tL, 20),
h2(1).FaceColor = col1;
h2(1).FaceAlpha = 0.6;
h2(1).EdgeColor = col1;
xlim([100, 650]), ylim([0, 10]),
xticks([100:100:600]), 
%set(gca,'box','off');
xlabel('Feedback-Locked Time (ms)','fontsize', 14)
title(['\rmLate Component Onset Times'], 'fontsize', 14)


saveas(gcf,['/Volumes/Project0270/Analysis/FINAL GRAPHS/', 'onset_hist.png'])

colour = [83, 134, 139; 250, 128, 114] ./ 256;

figure,
subplot 211;
h1 = histogram(tE, 'binWidth', 13),
h1(1).FaceColor = colour(1,:)
h1(1).EdgeColor = colour(1,:);
h1(1).FaceAlpha = 0.6;
xlim([100, 650]), ylim([0, 12]), 
xticks([200:100:600]), yticks([5, 10])
xlabel('Feedback-Locked Time (ms)', 'fontsize', 16)
title(['\rmEarly Component Onset Times'], 'fontsize', 16)
ax1 = gca;
ax.FontSize = 17;
box off;

subplot 212; 
h2 = histogram(tL, 'binWidth', 13),
h2(1).FaceColor = colour(2,:);
h2(1).FaceAlpha = 0.6;
h2(1).EdgeColor = colour(2,:);
xlim([100, 650]), ylim([0, 12]),
xticks([200:100:600]), yticks([5, 10])
xlabel('Feedback-Locked Time (ms)','fontsize', 16)
title(['\rmLate Component Onset Times'], 'fontsize', 16)
box off
saveas(gcf, 'latency_histogram.png')

%saveas(gcf, ['/Volumes/Project0270/Analysis/Figures_SVG/', 'histograms.eps'], 'epsc');


%saveas(gcf,['/Volumes/Project0270/Analysis/FINAL GRAPHS/', 'onset_hist.png'])

% save tE & tL for R histogram 
X = table([1:48 1:48]', [tE'; tL'], 'VariableNames', [{'subj'}, {'latency'}])
X.comp(1:48) = string('early')
X.comp(49:96) = string('late') 
writetable(X, 'components.csv')


%% visualise scalp maps for late component subgroups

% early-peaking subgroup
late1 = find(tL <= 410)
A_L1= []; 
for i=1:length(late1)
    sub = squeeze(a_norm_group(late1(i),offset==tL(late1(i)),:));
    A_L1=[A_L1 sub];
    offset_l1(i) = tL(late1(i));
    clear sub
end
mean(offset_l1)

% late-peaking subgroup
late2 = find(tL > 410)
A_L2= []; 
for i=1:length(late2)
    sub = squeeze(a_norm_group(late2(i),offset==tL(late2(i)),:));
    A_L2=[A_L2 sub]; 
    offset_l2(i) = tL(late2(i));
    clear sub
end
mean(offset_l2)

figure;
subplot 211; topoplot(nanmean(A_L1,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); title('Mean offset: 341 ms', 'FontSize', 14)
subplot 212; topoplot(nanmean(A_L2,2),eloc,'electrodes','off'); colormap(slanCM('rainbow')); title('Mean offset: 475 ms', 'FontSize', 14)
saveas(gcf, 'late_component_subgroups.png')

% correlation between early-peaking and late-peaking subgroup scalp maps
[r, p] = corr(nanmean(A_L1,2), nanmean(A_L2,2), 'type', 'pearson')


