function [V,pe,pa,pb,alpha,beta,lrate,gamma,peabs,a_t,slope,err,bic]=rl_fits2sym_dyna(X)

% X matrix as N x 4 (N = trials)
% 1st column: Choices for option A
% 2nd column: Choices for option B
% 3rd column: Reward/Feedback Received 
% 4th column: Start of new block

% References:
% 1) Determining a role for ventromedial prefrontal cortex in encoding action-based value signals during reward-related decision making
%    Jan Glascher, Alan N. Hampton and John P. OÕDoherty
% 2) The role of the ventromedial prefrontal cortex in abstract state-based inference during decision making in humans
%    Alan N. Hampton, Peter Bossaerts, and John P. OÕDoherty
% 3) Neural computations underlying action-based decision making in the human brain
%    Klaus Wunderlich, Antonio Rangel, and John P. O'Doherty

[alpha,beta,lrate,gamma,err] = quickfit_lr2sym_dyna(X);

% Some initializations
n = size(X,1);
V = zeros(n,2); 
V(1,1)=0; V(1,2)=0;
pe = zeros(n,1);
pa = zeros(n,1);
pb = zeros(n,1);
peabs = zeros(n,1);
a_t = zeros(n,1);
slope = zeros(n,1);
TINY = 1e-100;

% rebuild Values and PE's
for i=1:n
    
    if X(i,4),
        pe(i)=TINY; peabs(i) = TINY; a_t(i) = TINY;
        V(i,1)=0.5; V(i,2)=0.5;
        pa(i,1)=0.5; pb(i,1)=0.5; 
        slope(i)=0;
    end
   
	pa(i) = 1 / (1 + exp(-(beta*(V(i,1)-V(i,2))-alpha))); 
	pb(i) = 1 - pa(i);     
    
    if X(i,1)
        pe(i) = X(i,3) - V(i,1);
        if i==1 || X(i,4)==1
            peabs(i) = abs(pe(i));
            a_t(i) = lrate; % ?
        else
            peabs(i) = peabs(i-1)*(1-lrate) + abs(pe(i))*lrate; % ?
            slope(i) = (peabs(i)-peabs(i-1)) / ((peabs(i)+peabs(i-1))/2 + TINY);
            fm = sign(slope(i))*(1-exp(-(slope(i)/gamma)^2));
            if slope(i)>=0, a_t(i) = a_t(i-1) + fm*(1-a_t(i-1)); else a_t(i) = a_t(i-1) + fm*a_t(i-1); end
        end  
        V(i+1,1) = V(i,1) + a_t(i)*pe(i);        
        V(i+1,2) = V(i,2);
    elseif X(i,2)
        pe(i) = X(i,3) - V(i,2);
        if i==1 || X(i,4)==1
            peabs(i) = abs(pe(i));
            a_t(i) = lrate;
        else
            peabs(i) = peabs(i-1)*(1-lrate) + abs(pe(i))*lrate;
            slope(i) = (peabs(i)-peabs(i-1)) / ((peabs(i)+peabs(i-1))/2 + TINY);
            fm = sign(slope(i))*(1-exp(-(slope(i)/gamma)^2));
            if slope(i)>=0, a_t(i) = a_t(i-1) + fm*(1-a_t(i-1)); else a_t(i) = a_t(i-1) + fm*a_t(i-1); end
        end  
        V(i+1,2) = V(i,2) + a_t(i)*pe(i);        
        V(i+1,1) = V(i,1);
    end 
    
end

V = V(1:n,:);

% BIC = -2*logL + M*log(N)/N - M: fitted parameters, N: trials
m = 4; % alpha, beta, lrate, gamma
bic = 2*err + m*log(n)/n;