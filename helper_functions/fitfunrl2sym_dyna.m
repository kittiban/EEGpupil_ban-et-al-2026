function err = fitfunrl2sym_dyna(q)
%FITFUNRL Used by QUICKFITRL.

global Data
TINY = 1e-100;

ca = Data(:,1);	 % binary vector with item 1 choices
cb = Data(:,2);	 % binary vector with item 2 choices
rt = Data(:,3);  % binary vector with rewarded choices
bk = Data(:,4);  % binary vector with start of new block

n = length(ca);
na = sum(ca);
nb = sum(cb);

% Some initializations
V = zeros(n,2); 
V(1,1)=0; V(1,2)=0;
pe = zeros(n,1);
pa = zeros(n,1);
pb = zeros(n,1);
peabs = zeros(n,1);
a_t = zeros(n,1);
slope = zeros(n,1);

for i=1:n

    if bk(i),
        pe(i)=TINY; peabs(i) = TINY; a_t(i) = TINY;
        V(i,1)=0.5; V(i,2)=0.5;
        pa(i,1)=0.5; pb(i,1)=0.5;
        slope(i) = 0;
    end
    
	pa(i) = 1 / (1 + exp(-(q(2)*(V(i,1)-V(i,2))-q(1))));
	pb(i) = 1 - pa(i);
	
    if ca(i)
        pe(i) = rt(i) - V(i,1); 
        if i==1 || bk(i)==1
            peabs(i) = abs(pe(i));
            a_t(i) = q(3);
        else
            peabs(i) = peabs(i-1)*(1-q(3)) + abs(pe(i))*q(3);
            slope(i) = (peabs(i)-peabs(i-1)) / ((peabs(i)+peabs(i-1))/2 + TINY);
            fm = sign(slope(i))*(1-exp(-(slope(i)/q(4))^2));
            if slope(i)>=0, a_t(i) = a_t(i-1) + fm*(1-a_t(i-1)); else a_t(i) = a_t(i-1) + fm*a_t(i-1); end
        end
        V(i+1,1) = V(i,1) + a_t(i)*pe(i);
        V(i+1,2) = V(i,2);
    elseif cb(i)
        pe(i) = rt(i) - V(i,2);
        if i==1 || bk(i)==1
            peabs(i) = abs(pe(i));
            a_t(i) = q(3);
        else
            peabs(i) = peabs(i-1)*(1-q(3)) + abs(pe(i))*q(3);
            slope(i) = (peabs(i)-peabs(i-1)) / ((peabs(i)+peabs(i-1))/2 + TINY);
            fm = sign(slope(i))*(1-exp(-(slope(i)/q(4))^2));
            if slope(i)>=0, a_t(i) = a_t(i-1) + fm*(1-a_t(i-1)); else a_t(i) = a_t(i-1) + fm*a_t(i-1); end
        end  
        V(i+1,2) = V(i,2) + a_t(i)*pe(i);
        V(i+1,1) = V(i,1);
    end
    
end

pa = pa - (pa > .999999)*TINY + (pa < .0000001)*TINY;
pb = pb - (pb > .999999)*TINY + (pb < .0000001)*TINY;

err = -(sum(ca.*log(pa))/na + sum(cb.*log(pb))/nb);
