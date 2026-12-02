clear all
close all

tbase = 100; % this is the baseline period defined during epoching (NOT whether baseline correction was performed)
offset = [-100:10:800];
duration = 60;
method = 1; % 0: logistic regression, 1: Fisher's
gamma = 0; % gamma = 1: discard covariance values, adding some degree of regulatisation: gamma=0.01/0.05 (near 0)
skipLOO = 0; % whether to skip the leave-one-out validation, 1 = skip & 0 = go
eigratio = 0;

% cell array of participants IDs
subj_id = [{}];

% Raw data path
filepath = '';
filepath_plots = ''; 

fprintf('Beginning discriminant analysis per subject\n');

Az_group = zeros(length(subj_id),length(offset));

for sidx = 1:length(subj_id)
    
    fprintf('Processing subject: %s\n', subj_id{sidx})
    
    % load epoched EEG data
    data_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fbk_tbase_0_offset800']; % name of the epoched data file for subjects
    load([filepath, data_filename]) 
    
    % load events file containing behavioural measures
    events_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_events']; % name of the events file for subjects    
    load([filepath, events_filename])
    
    fprintf('Offset: ')
    for i = 1:length(offset)
        
        fprintf('%d, ', offset(i))
        
        [X, truth] = get_X(epochedData, subj_events.outcm, [0 1], offset(i)+tbase, duration);
        [Azloo(i),Azsig,Y(i),a(i,:),v(i,:),DD(i),Azloomedian(i)] = single_trial_analysis(X, truth, duration, skipLOO, [0 500 0.01], eigratio, gamma, method);
        
        % store Y values in chronological order
        YY(i,find(subj_events.outcm)) = mean(Y(i).condB,1); % pos
        YY(i,find(subj_events.outcm==0)) = mean(Y(i).condA,1); % neg
        
        % store Y values per condition
        YY_pos(i,:) = mean(Y(i).condB,1); % pos
        YY_neg(i,:) = mean(Y(i).condA,1); % neg

    end
     
   % Plot Az values
    figure;plot(offset, Azloo, 'k'); hold off;
    title(['Az values, Participant: ' subj_id{sidx}]);
    xlim([offset(1) offset(end)])
    saveas(gcf, [filepath_plots subj_id{sidx} '_Az.png'])

    % Save each participant's LDA output
    fprintf(['\nSaving data...']);
    save([filepath, data_filename,'_eigratio' num2str(eigratio) '_LDA'],'Azloo', 'Y', 'YY', 'YY_pos', 'YY_neg', 'a', 'v', 'DD', 'Azloomedian'); % 'good_channels' for old group
    fprintf('\n');

    Az_group(sidx,:) = Azloo;
    Az_sig(sidx) = Azsig;
    
    clear Azloo Y YY a v Azloomedian Azsig DD YY_pos YY_neg
end


% Save group values
save(['Az_group'],'Az_group', 'offset', 'Az_sig');
  