clear all
close all

filepath = '';

% cell array of participant IDs
subj_id = [{ }];

fs = 40;        % pupilometry sampling rate in Hz
rmvblinks = 1;  % remove or correct eye blinks? 0: blinks removed, 1: blinks corrected
eye = 0;        % data from which eye?  0: both, 1: left, 2: right
nblocks = 4;    % number of blocks


for sidx = 1:length(subj_id)
    fprintf('Processing subject: %s, file: ', subj_id{sidx})
    
    for i=1:nblocks
        fprintf('%d, ', i);
        
        % read gazedata file
        A = dlmread([filepath subj_id{sidx} '_gaze' num2str(i) '.txt']);
        
        switch rmvblinks
            
            case 0
                % find invalid pupil data points
                valid_idx = find(A(:,6)~=-10000);
                % remove from time array
                t = A(valid_idx,2);
                % remove from pupil array and compute average diameter across both eyes
                pupil_l = A(valid_idx,6); pupil_r = A(valid_idx,7);
                
                switch eye
                    case 0
                        pupil = (pupil_l + pupil_r) ./2;
                    case 1
                        pupil = pupil_l;
                    case 2
                        pupil = pupil_r;
                end
        
            case 1
                % remove from time array
                t = A(:,2);
                % remove from pupil array and compute average diameter across both eyes
                pupil_l = A(:,6); pupil_r = A(:,7);
                pupil = (pupil_l + pupil_r) ./2;
                
                % identify start and end points of all blinks
                % (i.e. all sequences of invalid data points more than x elements long)
                [ blink_onsets, blink_offsets ] = tobii_blink_detect( pupil, 2 );
                
                for bi=1:length(blink_onsets), pupil(blink_onsets(bi):blink_offsets(bi)+1)=-1; end
                
                clear bi blink_onsets blink_offsets
                
                % find invalid pupil data points
                valid_idx = find(pupil~=-10000);
                % remove from time array
                t = t(valid_idx);
                % remove from pupil array and compute average diameter across both eyes
                pupil = pupil(valid_idx);
                        
                % find blink onset/offset on pruned data
                [ blink_onsets, blink_offsets ] = tobii_blink_detect( pupil, 1 );
                
                % set pupil data during blinks to the mean pupil response
                for bi=1:length(blink_onsets), pupil(blink_onsets(bi):blink_offsets(bi)+1)=mean(pupil(pupil~=-1)); end
                pupil = pupil(1:length(t)); % if the last data point is -1 we would be adding an extra sample due to the line above
                
                %figure; plot(t, pupil); hold on;
                % replace all zeros in pupil with linearly interpolated values in the range -100 to +100 ms around missed events
                twin = round(100 / (1000/fs));
                for bi=1:length(blink_onsets)
                    if (blink_offsets(bi)+twin+2 > length(pupil)) || (blink_onsets(bi)-twin-1 < 1), continue, end
                    ttmp = [blink_onsets(bi)-twin-1:blink_onsets(bi)-1 blink_offsets(bi)+2:blink_offsets(bi)+twin+2];
                    pupil(blink_onsets(bi):blink_offsets(bi)+1) = interp1(t(ttmp), pupil(ttmp), t(blink_onsets(bi):blink_offsets(bi)+1));
                end

                clear bi blink_onsets blink_offsets
                
                %plot(t, pupil,'r'); hold on;
        end
        
        % interpolate so that we move exactly in steps of requested sampling frequency
        tt = [t(1):1000/fs:t(end)];
        pupil = interp1(t, pupil, tt);
        % bandpass filter the data between 0.01 and 4 Hz
        pupil = BPfilter(pupil, [0.01 4], fs);
        % z-score the pupil data
        pupil = zscore(pupil);
        % extract event indices (these should be used to index pupil array)
        event_t = A(find(A(:,8)),2); event_idx = zeros(1,length(event_t));
        for ei=1:length(event_t), [~,event_idx(ei)]=min(abs(tt-event_t(ei))); end        
        
        % convert time in seconds
        tt = tt./1000; event_t = event_t./1000;
        figure; plot(tt, pupil); hold on;
        xlabel('Time (s)', 'fontsize', 20)
        ylabel('Pupil diameter (z-scored)', 'fontsize', 20)
        title(['Subject: ' subj_id{sidx} ' Block: ' num2str(i)])
                
        % save pre-processed data
        save([filepath subj_id{sidx} 'processed_gazedata' num2str(i)],'tt','pupil','event_t','event_idx');
        
        clear t tt pupil event_t event_idx pupil_l pupil_r A valid_idx
    end
    
    fprintf('\n');
end
fprintf('Done!\n');