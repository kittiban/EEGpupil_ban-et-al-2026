function U = eyecalibrate(filepath, filename, datachannels, subj_badchs, fsr, hp_freq, blinks, eyeVert, show, chan_flipped, subj_id)

%filepath = '../EEGData/pilot_subject01/';
%filename = 'eyecalibrate_pilot_sub01';
%datachannels = 1:64;
%fsr = 10;
%hp_freq = 0.5;

%% PROCESSING EYE CALIBRATION DATA

dur_blink = 8;  % eye-blink duration in secs
dur_mov = 1;    % duration of Left/Right and Up/Down movements

% read the header file
hdr=read_brain_recorder_vhdr([filepath,filename,'.vhdr'],'r');
% extract some header info
D = hdr.NS; % number of channels
N = hdr.SPR; % total number of samples
fs = hdr.SampleRate; % sampling frequency
sclose(hdr); %close file

% initialize eyedata matrix
eyedata = zeros(length(datachannels),floor(N/fsr));


 % to flip amp1 and amp2 electrodes
if chan_flipped == 1
   datachannels = [33:64, 1:32];
end

for i=1:length(datachannels)
    
    % read all data from one channel at a time
    hdr = read_brain_recorder_vhdr([filepath,filename,'.vhdr'],'r',datachannels(i));
    X = sread(hdr,inf)';
    sclose(hdr);
    
    if length(hp_freq)==1
        %tmpdata = HPfilter(resample(X,1,fsr),hp_freq,fs/fsr);
        tmpdata = HPfilter(decimate(X,fsr),hp_freq,fs/fsr);
    elseif length(hp_freq)==2
        %tmpdata = BPfilter(resample(X,1,fsr),hp_freq,fs/fsr);
        tmpdata = BPfilter(decimate(X,fsr),hp_freq,fs/fsr);
    else
        error('Incorrect definition of filter cutoff frequencies. Quitting...');
    end
    eyedata(i,:) = tmpdata; clear tmpdata;
    
end

% get eye-blink events
eyeblinks = read_brain_recorder_vmrk(filepath,filename,'S 10'); 

% extract eye blinks (1st PC)
tmp=eyedata(:,round(eyeblinks{2,1}/fsr):round(eyeblinks{2,1}/fsr)+dur_blink*fs/fsr);
tmp=tmp-repmat(mean(tmp,2),[1 length(tmp)]);
[vb,tmp]=eig(tmp*tmp');
V(:,1)=vb(:,end);
Proj = V(:,1)*pinv(V(:,1))*tmp;  

if ~blinks
    
    % get eye-movement events (double check these)
    eyeL = read_brain_recorder_vmrk(filepath,filename,'S 20');
    eyeR = read_brain_recorder_vmrk(filepath,filename,'S 30');
    eyeU = read_brain_recorder_vmrk(filepath,filename,'S 40');
    eyeD = read_brain_recorder_vmrk(filepath,filename,'S 50');
    
    idxL=[]; idxR=[]; idxU=[]; idxD=[];
    
    for i=1:size(eyeR,2)
        idxL=[idxL round(eyeL{2,i}/fsr):round(eyeL{2,i}/fsr)+dur_mov*fs/fsr];
        idxR=[idxR round(eyeR{2,i}/fsr):round(eyeR{2,i}/fsr)+dur_mov*fs/fsr];
        idxU=[idxU round(eyeU{2,i}/fsr):round(eyeU{2,i}/fsr)+dur_mov*fs/fsr];
        idxD=[idxD round(eyeD{2,i}/fsr):round(eyeD{2,i}/fsr)+dur_mov*fs/fsr];
    end
    
    % extract horizontal and vertical eye motion
    V(:,2) = mean(eyedata(:,idxL),2)-mean(eyedata(:,idxR),2);
    if ~eyeVert
        V(:,3) = mean(eyedata(:,idxU),2)-mean(eyedata(:,idxD),2);
    end
    
end

V = V./repmat(sqrt(sum(V.^2)),[length(datachannels) 1]);

if show
    %visualize eye components to make sure they are extracted Ok...
    figure(2);
    %[eloc] = readlocs('efMRIcap64.elp', 'filetype', 'besa');
    [eloc] = readlocs('passiveCap64.elp', 'filetype', 'besa');
    eloc(subj_badchs)=[];
    
    for topoi=1:size(V,2),
        subplot(3,1,topoi); topoplot(V(:,topoi), eloc, 'electrodes', 'numbers');
        if topoi==1, title('Eye Blinks'); end
        if topoi==2, title('Horizontal eye-movements'); end
        if topoi==3, title('Vertical eye-movements'); end
    end
    drawnow;
end

% this will project out eye artifacts later
U = (eye(size(V,1))-V*pinv(V));

clear V vb tmp eyedata eyevents events D N fs topoi eloc

end
