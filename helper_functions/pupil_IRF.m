function [ t, h ] = pupil_IRF( w, tmax, dip, tdur, fs )
%canonical pupil impulse response function
%   w       width of the impulse response function (IRF) - smaller numbers bigger spread
%   tmax    time-to-peak of the IRF in msecs
%   dip     relative amplitude (to peak response) of double gamma function (if requested)
%   tdur    total IRF duration in msecs
%   fs      sampling frequency in Hz
%
% if w and tmax are two-element vectors use a double gamma function
% e.g. [ t, h ] = pupil_IRF( [8 30], [800 1900], 0.6, 3000, 40 );


if length(w)==1 && length(tmax)==1
    t = 0 : 1000/fs : tdur;
    h = t.^w.*exp(-t.*w/tmax);
    h = h ./ max(h);
elseif length(w)==2 && length(tmax)==2
    t = 0 : 1000/fs : tdur;
    h1 = t.^w(1).*exp(-t.*w(1)/tmax(1)); h1 = h1 ./ max(h1);
    h2 = t.^w(2).*exp(-t.*w(2)/tmax(2)); h2 = h2 ./ max(h2);
    h = h1 - dip.*h2; 
    h = h ./ max(h);
else
    error('Make sure parameters w and tmax have equal lengths');
end

end

