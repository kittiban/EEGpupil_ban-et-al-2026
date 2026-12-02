clear all
close all

mac = 1;  % 1: Kitti's mac, 0: from grid
tbase = 100; % this is the baseline period defined during epoching (NOT whether baseline correction was performed)
offset = [-100:10:600]; 
duration = 60;

if mac 
data_filepath = ['/Volumes/Project0270/Data/Final_EEG_data/'];
surprise_filepath = '/Volumes/Project0270/Tools/mfiles/Final scripts/RL model/';
peak_filepath = ['/Volumes/Project0270/Analysis/LDA_group_files/'];
else
data_filepath = ['/analyse/Project0270/Data/Final_EEG_data/'];
surprise_filepath = '/analyse/Project0270/Tools/mfiles/Final scripts/RL model/';
peak_filepath = ['/analyse/Project0270/Analysis/LDA_group_files/'];
end

load([surprise_filepath, 'RLdyna_model.mat']);
load([peak_filepath, 'ALL_peak_latencies_nobaseline_corr.mat']);


% Use this subject order (consistent with event_checks script)
subj_id = [{'td02', 'bz05', 'br07', 'fk07', 'fs09', 'gf06', 'jm04', 'ja07', 'ms04', 'ms16', 'pc05', 'si12', 'sj08', 'sp01', 'se12', 'ts02', 'zg05',  ...
     'QZ', 'MP', 'HC', 'CT', 'KS', 'TW', 'LP', 'GD', 'SK2', 'MN', 'GM', 'LB', 'LP2', 'MP2', ...
     'AG', 'NB', 'JB', 'AC', 'ER', 'LM3', 'AV', 'ZS', 'ML', 'IC', 'TB', 'VK', 'EK', 'MP3', 'VN', 'FM', 'TK'}];
 
 for sidx = 1:length(subj_id)
     
    fprintf('Processing subject: %s\n', subj_id{sidx})
    
    % load surprise LDA output
    if sidx <32
    surprise_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fbk_tbase0_eigratio0_pe_dim_quant']; % name of the epoched data file for subjects
    else 
    surprise_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fbk_tbase0_eigratio0_pedim0_LDA']; % name of the epoched data file for subjects
    end 
    load([data_filepath, surprise_filename]);
    
    epoched_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_epoched_fbk_tbase0'];
    load([data_filepath, epoched_filename]);
    
    events_filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata_events']; % name of the events file for subjects    
    load([data_filepath, events_filename])
     

    % Step 1 :find the trials (2 blocks) left out from the surprise LDA
    subj_PEs = abs(model(sidx).pe);
    surprise = -1*ones(1,length(subj_PEs));

    
    surprise((subj_PEs <= edges(2)) & (subj_PEs >= edges(1))) = 0;  % low-ish surprise
    surprise((subj_PEs > edges(2)) & (subj_PEs <= edges(3))) = 1;  % high-ish surprise
    
    % Step 2: get X (like in LDA)
    if sidx < 32
    good_channels = setdiff([1:64], subj_events.crr_channels);
    epochedData = epochedData(good_channels,:,:);
    end 
    
    
    for i = 1:length(offset)
    [X, truth] = get_X(epochedData, surprise, [0 1], offset(i)+tbase, duration);
    
    % Step 3: apply v (weight vector) to get Y estimates of blocks missed out in surprise LDA
    v_peak = v(i,:);
    
    vv = v_peak(1:end-1);
    vv(subj_events.crr_channels) = [];
    
    y = X' * vv' + v_peak(end)'; % predicted y
    y = reshape(y,[duration length(truth)]);
   
    YY_llpe(i,:) = mean(y(:,1:sum(truth==0)),1); % low-ish surprise
    YY_hhpe(i,:) = mean(y(:,sum(truth==0)+1:end),1); % high-ish surprise
    end 
    
    
    % Create a chronologically-ordered, single Y vector that contains all the trials
     surpr = zeros(1,length(subj_PEs));
     surprise_Y = zeros(1, length(YY));
     
     surpr(subj_PEs > edges(end)) = 1;  % 1: highest surprsie
     idx1 = find(surpr == 1);
     surprise_Y(idx1) = mean(YY_hpe);

     surpr(subj_PEs < edges(1)) = 2; % 0: lowest surprise 
     idx2 = find(surpr == 2);
     surprise_Y(idx2) = mean(YY_lpe);
     
     
     surpr((subj_PEs > edges(2)) & (subj_PEs <= edges(3))) = 3;  % high-ish surprise
     idx3 = find(surpr == 3);
     surprise_Y(idx3) = mean(YY_hhpe);

     surpr((subj_PEs <= edges(2)) & (subj_PEs >= edges(1))) = 4;  % low-ish surprise
     idx4 = find(surpr == 4);
     surprise_Y(idx4) = mean(YY_llpe);
     
     
    
    % Save the early value, late value, & surprise YYs for each subject 
    % (broken down into early+, early-, late+, late- parts)
    
    
    % surprise
    surprise_component.surprise_highneg = YY_lpe;
    surprise_component.surprise_lowneg = YY_llpe;
    surprise_component.surprise_lowpos = YY_hhpe;
    surprise_component.surprise_highpos = YY_hpe;

    save_name = [subj_id{sidx} '_components'];
    save(['/Volumes/Project0270/Analysis/All components/', subj_id{sidx} '_surprise_binned_YYs'],'surprise_component', 'surprise_Y');

    
    clear subj_PEs surprise good_channels epochedData X truth v_peak y YY_hhpe YY_hpe YY_llpe YY_lpe surprise_highneg surprise_component edges save_name surprs idx1 idx2 idx3 idx4 surprise_Y
    
 end