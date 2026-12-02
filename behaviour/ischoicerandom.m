
function [n,c,binop,subj]=ischoicerandom;

filepath = '';

% cell array of participants
subj = [{}];

% retrieve number of subject 
n_sj = length(subj);

for sj = 1 : n_sj;
   load([filepath subj{sj} '_log.mat']);
    
    A(A(:,2)==-1,:) = []; % remove no-choice trials
    n(sj)     = size(A,1); % number of trials
    c(sj)     = sum(A(:,1)); % number of correct choices
    binop(sj) = binopdf(c(sj),n(sj),0.5); % binomial probability
   
end

subj = find(binop>=0.01);
if ~isempty(subj)
    fprintf('\nSubjects choosing at random are:')
    disp(subj); fprintf('\n');
    
end

plot(binop)
ylim([0, 0.05])
title(['Binomial probability per participant'])
xlabel(['Participants'])
ylabel(['Binomial Probability'])
hold on
yline([0.01], 'r')
legend(['Participant Binomial Probability'], ['p=0.01'])
find(binop >= 0.01) % to check whether to exclude any participant based on chance performance

figure, plot(c ./ n)
title(['Percantage of correct responses per participant'])
xlabel(['Participants'])
ylabel(['Percentage of correct responses'])

end
