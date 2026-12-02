function events=calibrate(eyeevents,mrk,fs,fsr)

% mrk are the port events - blinks, left, right, up, down 

% initialize events channel - same length as eye events
events=ones(1,length(eyeevents));

% mark eye-blink range
idx=find(eyeevents==mrk(1));
events(idx(1)-500:idx(1)+8500)=2;

x = abs(eyeevents);

quantizer=[0 mrk];
[dum,qidx] = min(abs( repmat(quantizer(:),[1 length(x)]) - repmat(x,[length(quantizer),1])));
xq = quantizer(qidx);

tmpi = find(xq);
tmpi = unique(tmpi .* (diff([0 tmpi]) > (fs*50/1000)));
eventon = tmpi(2:end)-1;
eventlevel = xq(eventon+(fs*10/1000)); % just in case there is a slow rise to event level extract peak 10ms after onset

idx=find(eventlevel==mrk(6));

% mark left/right range
idx1=find(eventlevel==mrk(2));
idx2=find(eventlevel==mrk(3));

for i=1:length(idx2)
    events(eventon(idx1(i)):eventon(idx2(i)))=3;
    events(eventon(idx2(i)):eventon(idx(1)))=4;
end

% mark up/down range
% mark left/right range
idx1=find(eventlevel==mrk(4));
idx2=find(eventlevel==mrk(5));

for i=1:length(idx2)
    events(eventon(idx1(i)):eventon(idx2(i)))=5;
    events(eventon(idx2(i)):eventon(idx(2)))=6;
end

% downsample
events=events(1:fsr:end);