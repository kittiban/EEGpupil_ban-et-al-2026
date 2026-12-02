function [X]=BPfilter(X,f,fs)

% f two elements vector (lower and upper cutoff)

% X as [Channels x Time]
[b,a]=butter(2,f/fs*2);

%[X]=filter(b,a,X')';
[X]=filtfilt(b,a,X')';

