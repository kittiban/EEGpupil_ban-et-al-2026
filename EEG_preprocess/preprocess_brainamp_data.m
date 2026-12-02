clear all
close all

addpath(genpath('biosig'))
addpath(genpath('eeglab_lite'))

subj_id = [{'AK', 'ZJ', 'FH', 'JA'}]; % participant ID
subj_badchs = [{[]}, {[]}, {[]}, {[]}]; % channels to exclude
eyecalib_version = [{[2]}, {[1]}, {[2]}, {[2]}]; % eyecalibration recording best run

% Add path to raw EEG data
filepath = '';

for sidx = 1:length(subj_id)
    
    fprintf('Processing subject: %s', subj_id{sidx})
    
    filename = [subj_id{sidx} '/' subj_id{sidx} '_gazedata']; % name of raw EEG file 
   
    if eyecalib_version{sidx} == 1
    eyefilename =  [subj_id{sidx} '/' subj_id{sidx} '_eyecalibrate']; % name of the eyecalibration file
    elseif eyecalib_version{sidx} == 2
    eyefilename =  [subj_id{sidx} '/' subj_id{sidx} '_eyecalibrate2']; % name of the eyecalibration file
    else
    eyefilename =  [subj_id{sidx} '/' subj_id{sidx} '_eyecalibrate3']; % name of the eyecalibration file
    end 

fd = 1000;              % desired frequency of final dataset in Hz
eye_flag = 1;           % 0: skip eye artefact removal 1: run eye artefact removal
blinksonly = 1;         % 1: to remove eye-blinks only, 0: all eye movements are removed
hp_freq = [0.5 40];     % filter cutoff frequencies in Hz [high pass filter if only one value is given, band pass if two numbers are provided]
show = 1;               % set to 1 to show results (e.g. eye movement artifacts)  
avg_ref = 1;            % re-reference to average, 0 is switched off
psd_flag = 1;           % plot power spectral density
notch_flag = 1;         % 1: notch filter at 50Hz, 0: switched off

% read the header file
fprintf(['Reading header info...']);
hdr = read_brain_recorder_vhdr([filepath, filename,'.vhdr'],'r');

% extract some header info
D = hdr.NS; % number of channels 
N = hdr.SPR; % total number of samples
fs = hdr.SampleRate; % sampling frequency
sclose(hdr); % close file

% ratio of actual and desired frequency
fsr = fs / fd;

% separate the channels EOG - reduction of eye movement and ECG - heart beat 
% and the corrupted channels defined by the user
datachannels = [1:64]; % data channels
extchannels = []; % EOG+ECG channels (to exclude channels)
datachannels = setdiff(datachannels, subj_badchs{sidx});

% initialize output matrix
Y = zeros(D,ceil(N/fsr));
% keep track of sample indices containing nans
nanidx=[]; chnan=zeros(1,D);

% begin pre-processing
fprintf(['\rProcessing channel...']);

for chidx = datachannels
    
    fprintf(['%d.'],chidx);
    
    % read all data from one channel at a time
    hdr = read_brain_recorder_vhdr([filepath,filename,'.vhdr'],'r',chidx);
    X = sread(hdr,inf)'; 
    sclose(hdr);
   
    % keep track of channels containing nan's (amplifier saturation)
    tmpidx = find(isnan(X)); X(tmpidx)=0;
    if ~isempty(tmpidx), chnan(chidx)=1; end
    
    if length(hp_freq)==1
        Y(chidx,:) = HPfilter(resample(X,1,fsr),hp_freq,fd);
    elseif length(hp_freq)==2
        Y(chidx,:) = BPfilter(resample(X,1,fsr),hp_freq,fd);
    else
        error('Incorrect definition of filter cutoff frequencies. Quitting...');        
    end
    
     if notch_flag==1
        Y(chidx,:) = NOTCHfilter(Y(chidx,:),[49,51],fd);
     end 
    clear X

end

if sum(chnan)~=0, disp(['Channels ' num2str(find(chnan)) ' contain NaNs. Considering removing from analysis...']); end

% remove corrupted channels
Y(subj_badchs{sidx},:)=[];

% eye-movement artefact removal
if eye_flag
   fprintf(['\nRemoving eye-movement artifacts...']);
   % estimate eye components
   U = eyecalibrate(filepath, eyefilename, datachannels, subj_badchs{sidx}, fsr, hp_freq, blinksonly, 0, show, chan_flipped, subj_id{sidx});
   %  project eye components out
   Y = U * Y;
 end  

% re-reference to average
if avg_ref && sum(chnan)==0
   fprintf(['\nComputing average reference...']);
   Y = Y - repmat(mean(Y,1),[length(datachannels) 1]);
end

if psd_flag
    fprintf(['\nPlotting PSD...']);
    Ps = getPowers(Y, fd, 20000);
    f = (fd/2)/size(Ps,2):(fd/2)/size(Ps,2):(fd/2);
    figure; plot(f, mean(Ps,1),'g'); hold on;
    saveas(gcf, [filepath,filename,'Power_spectrum.png'])
    clear Ps;
end

crr_channels = subj_badchs(sidx);

fprintf(['\nSaving preprocessed data...']);
save([filepath,filename,'_filtered'],'Y', 'crr_channels','chnan','fsr','fs','fd');

fprintf(['\nDone!\n']);

% visualise data
addpath(genpath('eeglab_2022'))
eeglab
eegplot(Y, 'srate', 1000, 'winlength', 10)

end
