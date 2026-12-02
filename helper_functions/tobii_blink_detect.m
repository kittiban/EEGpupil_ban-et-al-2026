function [ blink_onsets, blink_offsets ] = tobii_blink_detect( pupil, x )
%TOBII_BLINK_DETECT identify the onset and offset of blinks
%   pupil:  pupil time series
%   x:      how many consecutive missing points are required to count as blink
%
%   blink_onsets:  index of all blink onset times
%   blink_offsets: index of all blink offset times

        % identify start and end points of all blinks 
        % (i.e. all sequences of invalid data points more than 'x' elements long)
        len = size(pupil,1);
        f = find([true;diff(pupil)~=0;true]);
        blinks = zeros(1,len);
        blinks(f(1:end-1)) = diff(f);
        blink_onsets = find(blinks>x);
        blinks = cumsum(blinks(1:len))-(1:len);
        blink_offsets = find(blinks==x)+1;
        
end

