clear all
close all
  
% cell array of participant IDs
 subj_id = [{}];

filepath = '';

fs = 40;        % pupilometry sampling rate in Hz
rmvblinks = 1;  % remove or correct eye blinks? 0: blinks removed, 1: blinks corrected
eye = 0;        % data from which eye?  0: both, 1: left, 2: right
nblocks = 4;    % number of blocks


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% some parameter initialisations %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

singletrls = 1;     % show single trials? 0: no, 1: yes
rmvblinks = 1;      % which dataset to use? 0: blinks removed, 1: blinks corrected
eye = 0;            % data from which eye?  0: both, 1: left, 2: right
tbase_ms = 500;     % time for baseline correction in ms (relative to outcome time)
tpost_ms = 3000;    % time to consider after outcome onset in ms
er_comp = 1;        % compute mean (1) or median (0) pupil evoked response

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

pupil_er_p = [];
pupil_er_n = [];
pupil_der_p = [];
pupil_der_n = [];
pos_fb{length(subj_id)} = [];
neg_fb{length(subj_id)} = [];

% get average pupil response locked to event outcome
tbase = tbase_ms*(fs/1000);
tpost = tpost_ms*(fs/1000);
tdur = (-tbase_ms:1000/fs:tpost_ms)./1000;

for sidx = 1:length(subj_id)
    
    fprintf('Processing subject: %s', subj_id{sidx})
    
    ncnt = 0; % trial count
    pupil_er{sidx} = [];
    pupil_der{sidx} = [];
    
    % get feedback info from the log file
    log_data = load([filepath subj_id{sidx} '_full_log.mat']);
    log = log_data.A;
    log = round(log);
    fbk = log(:,3);
    
    % remove the last trial in each block (feedback time + tpost (3000ms)
    % as these are not available for all participants
    fbk = fbk([1:74, 76:149, 151:224, 226:299],:);
    
    % Get positive & negative feedback trials
    pos_fbk{sidx} = find(fbk==1);
    neg_fbk{sidx} = find(fbk==0);
    clear log fbk log_data
    
    for i=1:4
        load([filepath, subj_id{sidx} 'processed_gazedata' num2str(i)]);
        
        % fix for missing trials - remove last trial
        if length(event_idx)<75
            disp('Issue with missing trials...'); 
        end
        
        event_idx = event_idx(:, 1:74);

        ncnt = ncnt + length(event_idx);
        
        for ei=1:length(event_idx)
            pupil_er{sidx} = [pupil_er{sidx};  pupil(event_idx(ei)-tbase:event_idx(ei)+tpost)-mean(pupil(event_idx(ei)-tbase:event_idx(ei)))];
            pupil_der{sidx} = [pupil_der{sidx};  diff(pupil(event_idx(ei)-tbase:event_idx(ei)+tpost)-mean(pupil(event_idx(ei)-tbase:event_idx(ei))))];
        end
        clear tt pupil event_t event_idx
    end
    
    if er_comp
        pupil_er_p = [pupil_er_p; mean(pupil_er{sidx}(pos_fbk{sidx},:),1)];
        pupil_er_n = [pupil_er_n; mean(pupil_er{sidx}(neg_fbk{sidx},:),1)];
        pupil_der_p = [pupil_der_p; mean(pupil_der{sidx}(pos_fbk{sidx},:),1)];
        pupil_der_n = [pupil_der_n; mean(pupil_der{sidx}(neg_fbk{sidx},:),1)];
    else
        pupil_er_p = [pupil_er_p; median(pupil_er{sidx}(pos_fbk{sidx},:),1)];
        pupil_er_n = [pupil_er_n; median(pupil_er{sidx}(neg_fbk{sidx},:),1)];
        pupil_der_p = [pupil_der_p; median(pupil_der{sidx}(pos_fbk{sidx},:),1)];
        pupil_der_n = [pupil_der_n; median(pupil_der{sidx}(neg_fbk{sidx},:),1)];
    end
    
    % plot per-participant pupil response for positive & negative feedback
    figure
    if singletrls
        subplot 121; plot(tdur,mean(pupil_er{sidx}(pos_fbk{sidx},:),1),'r','linewidth',2);hold on;
        plot(tdur,mean(pupil_er{sidx}(neg_fbk{sidx},:),1),'b','linewidth',2); hold off
        subplot 122;
        plot(tdur,pupil_er{sidx}(pos_fbk{sidx},:),'color',[1 0 0 0.1]); hold on;
        plot(tdur,pupil_er{sidx}(neg_fbk{sidx},:),'color',[0 0 1 0.1]); hold off; 
    else
        plot(tdur,mean(pupil_er{sidx}(pos_fbk{sidx},:),1),'r','linewidth',2);hold on;
        plot(tdur,mean(pupil_er{sidx}(neg_fbk{sidx},:),1),'b','linewidth',2); 
    end
    set(gca, 'fontsize', 16, 'Xlim', [-tbase_ms./1000 tpost_ms./1000])
    title(subj_id(sidx))
    xlabel('Feedback locked time (s)', 'fontsize', 20)
    ylabel('Pupil diameter (z-scored)', 'fontsize', 20)
    legend('Positive Feedback', 'Negative Feedback')
    saveas(gcf, filepath, subj_id{sidx} '_pupil_response.png'])
    
    
    % graph with outliers with pupil outliers removed
    tmp_er = pupil_er{sidx};     
    stdthr = 3;
    flatthr = 0.11;
    win1 = 50:140;
    win2 = 30:120;
    show = 0;
    [outlier_idx] = pupil_OUTLIERS(tmp_er, stdthr, flatthr, win1, win2, show); 
    tmp_er(outlier_idx,:) = NaN;
    outliers_pupil{sidx} = outlier_idx;
     
    figure;
    subplot 121; plot(tdur,nanmean(tmp_er(pos_fbk{sidx},:),1),'r','linewidth',2);hold on;
    plot(tdur,nanmean(tmp_er(neg_fbk{sidx},:),1),'b','linewidth',2); hold off
    subplot 122;
    plot(tdur,tmp_er(pos_fbk{sidx},:),'color',[1 0 0 0.1]); hold on;
    plot(tdur,tmp_er(neg_fbk{sidx},:),'color',[0 0 1 0.1]); hold off; 
    title([subj_id{sidx} ' (outliers removed)'])
    saveas(gcf, [filepath, subj_id{sidx} '_outliers_rmvd.png']);

    fprintf('\n');
    clear tmp_er outlier_idx
    
end

fprintf('Done!\n');

% save epoched data
save([filepath 'all_pupildata_eye' num2str(eye) '_rmvblinks', num2str(rmvblinks), '_mean', num2str(er_comp), '_prepost-',num2str(tbase_ms),'-',num2str(tpost_ms),'ms'],'subj_id','tdur','pupil_er','neg_fbk','pos_fbk','pupil_er_p','pupil_er_n', '');
save([fileapth, 'pupil_outliers'], 'outliers_pupil');
