function [X]=LPfilter(X,f,fs)

% f one element vector (upper cutoff)

% X as [Channels x Time]
[b,a]=butter(2,f/fs*2,'low');

%[X]=filter(b,a,X')';
[X]=filtfilt(b,a,X')';

