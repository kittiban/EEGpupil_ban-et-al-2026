clear all
close all

tbase = 100;
offset = [200];
duration = 60;
method = 0; % 0: logistic regression, 1: Fisher's 
gamma = 0; % gamma = 1: discard covariance values, adding some degree of regulatisation: gamma=0.01/0.05 (near 0)
skipLOO = 0; % whether to skip the leave-one-out validation, 1 = skip & 0 = go
eigratio = 0;

% cell array of participants IDs
subj_id = [{}];

% EEG data path
filepath = '';

fprintf('Beginning discriminant analysis per subject\n');

for sidx = 1:length(subj_id)
    
    fprintf('Processing subject: %s', subj_id{sidx})
  
    data_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fdbk_tbase_0_offset800']; % name of the epoched data file for subjects
    events_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_events']; % events containing behavioural measures
    
    load([filepath, data_filename])
    load([filepath, events_filename])

    fprintf('Offset: ')
for i = 1:length(offset)
     fprintf('%d, ', offset(i))

     [X, truth] = get_X(epochedData, subj_events.outcm, [0 1], offset(i)+tbase, duration);
     [~,Azsig(i)] = single_trial_analysis(X, truth, duration, skipLOO, [1 1000 0.01], eigratio, gamma, method);
end 
     
% Save data
fprintf(['\nSaving data...']);
save([filepath, data_filename,'_LDA_sig'],'Azsig');

Azsig_group(:,sidx) = Azsig;

clear Azsig

end

% save group Azsig values
save(['Azsig_group'],'Azsig_group', 'offset');
 