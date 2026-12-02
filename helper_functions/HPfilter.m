function [X]=HPfilter(X,f,fs)

% X as [Channels x Time]
[b,a]=butter(2,f/fs*2,'high');
%[X]=filter(b,a,X')';
[X]=filtfilt(b,a,X')';

