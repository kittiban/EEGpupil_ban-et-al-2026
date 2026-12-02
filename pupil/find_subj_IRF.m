clear all
close all

filepath = '';
load([filepath, 'all_pupildata_eye0_rmvblinks1_mean1_prepost-500-3000ms.mat']);

% cell array of participants IDs
 subj_id = [{}];

 for sidx = 1:length(subj_id)
     
    % visualise pupil data 
    data = pupil_er{sidx};
    mean_pupil = mean(data);
    figure; plot(tdur, mean_pupil), title([subj_id{sidx}]);

    if sidx == 52
        mean_pupil= mean_pupil + 0.1;
        figure; plot(tdur, mean_pupil), title([subj_id{sidx}]);
    end

    peak1 = 0.1021; % to make the amplitude of the 1st peak = 1, divide pupil data by the amplitude of the 1st peak

    % find irf paramaters
    figure; plot(tdur, mean_pupil ./ peak1); hold on 
    [t, h] = pupil_IRF( [2.8 30], [950 2150], 0.73, 3000, 40 ); % calls pupil_IRF function
    plot(t ./ 1000, h);


    % Save irf parameters
    irf_new(sidx).w = [2.8 30];
    irf_new(sidx).tmax = [950 2150];
    irf_new(sidx).dip = [0.73];
    irf_new(sidx).subj_id = [subj_id{sidx}];
    irf_new(sidx).peak1 = [0.11]; 

 end
 
 save('subj_IRFs','irf_new');