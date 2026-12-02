function Ps = getPowers(data_s, fs, welch_window)

for chidx=1:size(data_s,1)

% set bounds to 1Hz & fs/2-1 Hz

%welch_window = 20000;  % window over which to compute psd (samples)
welch_overlap = 25; % percent
h = spectrum.welch('hamming', welch_window, welch_overlap);

%calculate the power of each of the data
%%%%%%DA 20 05 19 remove
if ~isnan(data_s(chidx,:)) %%%%this remove
pwr_s = psd(h, data_s(chidx,:), 'Fs', fs);
end%%%and this remove

Ps(chidx,:)=10*log10(pwr_s.Data);

end

%Ps = mean(Ps,1);

