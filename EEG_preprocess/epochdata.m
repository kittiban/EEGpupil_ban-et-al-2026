clear all
close all

% cell array of participant IDs
 subj_id = [{}];

% EEG data path
filepath = '';

fprintf('Beginning epoch loop per subject\n');

% Define epoching parameters
dur     = 60;               % Sliding window size (ms) - set to duration of training window for discriminator in LDA (30 ms on both sides of -100 ms & 600 ms)
tbase1   = -200;               % Baseline correction time (usually -100, measured in ms) , 0: skip baseline correction
epoch   = 'tfdbk';          % Desired epoch, 'tstim' or 'tresp' or 'tfbk'
offset = [-200 800];

for sidx = 1:length(subj_id)
    
    fprintf('\nProcessing subject: %s', subj_id{sidx})
  
    filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata']; % name of the EEG data file
    
    load([filepath, filename, '_filtered']) % load preprocessed EEG data
    load([filepath, filename, '_events']) % and corresponding events file 
    
    epochedData=[];
    tmpevents = eval(['subj_events.' epoch]);
    
     for i=1:length(tmpevents)
         
         if tbase1~=0
             baseline = repmat(mean(Y(:,tmpevents(i)+tbase1+1:tmpevents(i)),2), [1 offset(end)-offset(1)+dur]);
         else
             baseline = 0;
         end
         epochedData = [epochedData Y(:,tmpevents(i)+offset(1)-dur/2:tmpevents(i)+offset(end)+dur/2-1)-baseline];
         clear baseline
     end
     
    epochedData = reshape(epochedData, size(epochedData,1), size(epochedData,2)/length(tmpevents), length(tmpevents));
    
    % save epoched EEG data 
    fprintf(['\nSaving epoched data...']);
    save([filepath,filename,'_epoched_fdbk_tbase_',num2str(tbase1), '_offset' num2str(offset(2))],'epochedData');
    
end

fprintf('\nDone!\n');

