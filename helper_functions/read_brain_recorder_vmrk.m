function [allevents]=read_brain_recorder_vmrk(filepath,filename,ecodes);


fid=fopen([filepath,filename,'.vmrk'],'r');

allevents=[];
begin=0;
cnt=1;
delay=0;

while 1
    tline = fgets(fid);
    if ~ischar(tline), break, end
    if length(tline)>3, if (tline (1:4)=='Mk1='), begin=1; end, end
    if (begin==1) 
        tmp1=find(tline==',');
        tmp2=tline(tmp1(1)+1:tmp1(2)-1);
        if ~ischar(ecodes)
            tmp2=tmp2(find(tmp2~='S' & tmp2~=' '));
            if ismember(str2num(tmp2),ecodes) 
                allevents(1,cnt)=str2num(tmp2); 
                allevents(2,cnt)=str2num(tline(tmp1(2)+1:tmp1(3)-1))+delay;
                cnt=cnt+1;
            end
        else
            if strncmpi(tmp2,ecodes,length(ecodes)) 
                allevents{1,cnt}=tmp2; 
                allevents{2,cnt}=str2num(tline(tmp1(2)+1:tmp1(3)-1))+delay;
                cnt=cnt+1;
            end
        end
    end
end

fclose(fid);