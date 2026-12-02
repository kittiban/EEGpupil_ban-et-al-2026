clear all
close all

tbase = 100;
offset = [-100:10:800];
duration = 60;
method = 0; % 0: logistic regression, 1: Fisher's 
gamma = 0; % gamma = 1: discard covariance values, adding some degree of regulatisation: gamma=0.01/0.05 (near 0)
skipLOO = 0; % whether to skip the leave-one-out validation, 1 = skip & 0 = go
eigratio = 0;

% cell array of participant IDs
 subj_id = [{}];

% filepath for epoched EEG data
filepath = '';

for sidx = 1:length(subj_id)
    
    fprintf('Processing subject: %s', subj_id{sidx})

    % may be different for badEEG & good subjects
    data_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fdbk_tbase_0_offset800']; % name of the epoched data file for subjects
    events_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_events']; % events file containing behavioural measures
    
    epochedData = load([filepath, data_filename]);
    epochedData = epochedData.epochedData;

    subj_events = load([filepath, events_filename]);
    subj_events =  subj_events.subj_events;
    
    % augment truth label vector to match samples going into data matrix
    truth = subj_events.outcm;

    fprintf('Offset: ')
    % shuffle labels 
    for i = 1:length(offset)
        fprintf('%d, ', offset(i))
        [X, truth] = get_X(epochedData, subj_events.outcm, [0 1], offset(i)+tbase, duration);
        [Azloo(i,:), Azloomedian(i,:)] = single_trial_analysis_10foldCV(X, truth, duration, skipLOO, [0 10 0.01], eigratio, gamma, method);
    end 
    
    subj_LDA_10foldCV.subj = subj_id{sidx};
    subj_LDA_10foldCV.Azloo = Azloo;
    subj_LDA_10foldCV.Azloomedian = Azloomedian;

    % Save each participant's data
    fprintf(['\nSaving data...']);
    save([filepath, data_filename,'_LDA_10foldCV'],'subj_LDA_10foldCV');

    clear truth truth_aug subj_events truth_aug_perm Azloo Azloomedian Y a v DD 

end