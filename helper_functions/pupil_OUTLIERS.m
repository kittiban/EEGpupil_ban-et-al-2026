function [outlier_idx] = pupil_OUTLIERS(pupil_er, stdthr, flatthr, win1, win2, show)

% pupil_er:     epoched pupil data (TRIALS x TIME/SAMPLES)
% stdthr:       how many standard deviations away from the mean
% flatthr:      how much variability in individual trials to tolerate
%               (spotting flat lines due to long period of missing data (often associated with blinks)
% win1:         time window to apply the first rule to (stdthr)
% win2:         time window to apply the second rule to (flatthr)
% show:         visualise outlier trials

tmp = mean(pupil_er(:,win1),2)';
vartrl = std(pupil_er(:,win2)');

outlier_idx = find(tmp>mean(tmp)+stdthr*std(tmp) | tmp<mean(tmp)-stdthr*std(tmp) | vartrl<flatthr);

if show
    figure
    plot(pupil_er'); hold on
    plot(pupil_er(bad_idx,:)','k','linewidth',4);
end
