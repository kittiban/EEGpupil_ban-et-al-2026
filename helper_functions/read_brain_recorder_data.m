function [eegdata,hdr]=read_brain_recorder_data(filename)

% extract header info
hdr=sopen(filename,'r');

% sampling frequency for preprocessing and output
fsref = 1000;    
% get some header info
D=hdr.NS;
N=floor(hdr.SPR);
fs=hdr.SampleRate;
% ratio of given and desired fs
fsr = fs/fsref;
blklen = 2^14;   % processing block length - pick as large as memory allows

count=0;
% count-up the block lenghts we have read
Ntotal = count+round(N/fsr);

eegdata=[];
for i=1:ceil(N/blklen)  
  % select data to process
  blk=[1,blklen]+(i-1).*blklen;
  if blk(end)<=N, 
      X=sread(hdr,blklen/1000,(blk(1)-1)/1000);
  else
      X=sread(hdr,(N-(i-1).*blklen)/1000,(blk(1)-1)/1000);
  end
  
  eegdata=[eegdata; X];
  
end

eegdata=eegdata';