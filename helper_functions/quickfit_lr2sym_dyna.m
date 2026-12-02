function [alpha,beta,lrate,gamma,err]=quickfit_lr2sym_dyna(data)

global Data
Data = data;

q(1,1) = 0;    % alpha
q(2,1) = 2;    % beta
q(3,1) = 0.5;  % learning rate
q(4,1) = 1;    % gamma

%quick = fmincon(@(q) fitfunrl2sym_dyna(q), q, [],[],[],[],[-10; 0; 0; 0],[10; 20; 1; 10],[],optimset('Display','off','TolX',.0001,'Algorithm','interior-point'));
quick = fmincon(@(q) fitfunrl2sym_dyna(q), q, [],[],[],[],[-10; 0; 0.1; 0.01],[10; 20; 0.9; 10],[],optimset('Display','off','TolX',.0001));

% quick
alpha = quick(1,1);
beta  = quick(2,1);
lrate = quick(3,1);
gamma = quick(4,1);
err  = fitfunrl2sym_dyna(quick);