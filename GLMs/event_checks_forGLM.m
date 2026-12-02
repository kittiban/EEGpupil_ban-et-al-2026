clear all
close all

% event structure
%   subid - subject ID
%   nchid - no-choice trials (misses) - these indices are in original trial space and are to be used exclusively for re-indexing pupil data
%   tfdbk - onset time of feedback (ms)
%   outcm - feedback/outcome - 1: reward, 0: no-reward
%   tstim - onset time of decision stimuli
%   tresp - time of response execution
%   hisym - symbol with higher reward probability (1 or 2)
%   revsl - reversal indices (trials when a reversal took place)
%   rts   - rts in ms
%   acc   - accuracy (choosing symbol with higher Prob(reward) 1: correct, 0: error (note, this is different than feedback)
%   cho   - chosen symbol (1 or 2)
%   missing_data - trial indices for missing EEG data (these are also in original trial space, combine with nchid to re-index pupil data)

 subj_id = [{}];      % cell array of participant IDs
 subj_badchs = [{}];  % cell array of excluded EEG channels


 for sidx = 1:length(subj_id)
    

    filepath = ''; % EEG file path
    filepath_pupil = ''; % behavioural log files path 

    filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata']; % EEG data file name
    
    fprintf('Subject: %s\n', subj_id{sidx})
    [stimevents] = read_brain_recorder_vmrk(filepath, filename, [40]);
    [fbkevents] = read_brain_recorder_vmrk(filepath, filename, [25 48 49]);

    % stim events (EEG)
    A = fbkevents(1,:);
    A_t = fbkevents(2,:);
    A(A==25)=-1;
    A(A==48)=1; 
    A(A==49)=0;
    fbk_vmrk = A;
    
    % behavioural log events 
    B = dlmread([filepath_pupil subj_id{sidx} '.txt']);
    fbk_log = B(:,3)';
    rts = B(:,2)';
    reversals = B(:,7)';
    accuracy = B(:,1)';
    symbolChosen = B(:,4)';
    newBlock = B(:,8)';
    
    % Checks 
    if size(stimevents,2) ~=300
        disp('Fewer stim onsets');
    end
    
    if length(fbk_vmrk)~=length(fbk_log)
         disp('Different lengths')
    end
    
    if var(fbk_vmrk-fbk_log)~=0 
       disp('Different order')
    end
    
    % #### BOOK KEEPING - GET EVENTS #####
    
    % Events for all of our older subjects
    events(sidx).subid = subj_id{sidx};
    subj_events.subid = subj_id{sidx};

    % get rid of the last trial in each block, just like for pupil data
    % mark it as no-choice 
    A([75, 150, 225, 300]) = -1; 
    fbk_log([75, 150, 225, 300]) = -1; 
    
    % get pupil outlier trials to exclude
    load(['pupil_outliers']);
    pupil_outliers = outliers_pupil{sidx};
    
    % the last trial in each block has already been removed from here
    % to get the original trial index
    for idx = 1:length(pupil_outliers)
        if pupil_outliers(idx) < 75 
            pupil_idx(idx) = pupil_outliers(idx);
        elseif pupil_outliers(idx) >= 75 && pupil_outliers(idx) <= 148
            pupil_idx(idx) = pupil_outliers(idx) + 1;
        elseif pupil_outliers(idx) >= 149 && pupil_outliers(idx) <= 222
            pupil_idx(idx) = pupil_outliers(idx) + 2;
        elseif pupil_outliers(idx) >= 223
            pupil_idx(idx) = pupil_outliers(idx) + 3;
        end 
    end 
    
    % exclude pupil outlier trials 
    if isempty(pupil_outliers)
    else 
        A(pupil_idx) = -1;
        fbk_log(pupil_idx) = -1; 
    end 
        
    % this field (no-choice trials) is defined in original trial space
    % caution: don't attempt to index any of the other event fields with
    % this - it is present solely for reindexing pupil data
    events(sidx).nchid = find(fbk_log==-1);

    valid_trials = find(fbk_log~=-1);
    events(sidx).tfdbk = A_t(valid_trials);
    events(sidx).outcm = logical(fbk_log(valid_trials));

    % stim events and all logfile related variables are always in full dimensionality
    events(sidx).tstim = stimevents(2,valid_trials);
    events(sidx).tresp = stimevents(2,valid_trials) + rts(valid_trials);

    % we need reversal indices in reduced trial space (i.e. after no-choice trials have been removed)
    reversals = reversals(valid_trials);
    events(sidx).hisym = reversals;
    events(sidx).revsl = find(abs(diff(reversals)))+1;
    events(sidx).rts = rts(valid_trials);
    events(sidx).acc = accuracy(valid_trials);
    events(sidx).cho = symbolChosen(valid_trials);
    events(sidx).blk = newBlock(valid_trials);
    events(sidx).missing_data = missing_data; % caution: only relevant for readjusting pupil data - in original trial space
   
    % add the indices of removed channels (beyond the ones removed during EEG prr-processing)
    events(sidx).crr_channels = subj_badchs{sidx};
   
    clear pupil_idx nchid A B A_t accuracy fbk_log fbk_vmrk fbk_event pupil_outliers reversals rts stimevents subj_events symbolChosen
end

% ## After extracting pupil data make sure to first remove events(sidx).nchid which are defined in original trial space ##
% ## If there are missing pupil data then event structure should be updated with an additional field to ##
% ## indicate what these are - need to check for overlap with existing missing data or no-choice trials ##
save('allevents_for_GLM', 'events');

fprintf('Done!\n')