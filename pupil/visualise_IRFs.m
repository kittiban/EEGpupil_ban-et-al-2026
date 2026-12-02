clear all
close all

pupil_filepath = '';
irf_filepath = '';    

load([pupil_filepath, 'all_pupildat_eye0_rmvblinks1_mean1_prepost-500-3000ms.mat']);
load([irf_filepath, 'subj_IRFs.mat']);
  
% cell array of participants IDs
 subj_id = [{}];

  for i = 1:length(subj_id)
    [t, h] = pupil_IRF(correct_IRFs(i).w, correct_IRFs(i).tmax, correct_IRFs(i).dip, 3000, 40 ); % calls pupil_IRF function    
    figure, plot(t ./ 1000, h); hold on 
    if i == 52
    mean_pupil= mean(pupil_er{i}) + 0.1;
    plot(tdur,  mean_pupil ./ correct_IRFs(i).peak1);
    else
    plot(tdur,  mean(pupil_er{i}) ./ correct_IRFs(i).peak1);
    end
    title([correct_IRFs(i).subj_id ' PuRF'])
    hold off    
    saveas(gcf, [filepath, irf_new(i).subj_id '_IRFs.png'])
  end 
 
 %% Check if IRFs fit well after removing pupil outliers
 % (in line with pupil_REGfiles script)
 
 load(['correct_IRFs']);

 for i = 1:length(subj_id)
     % find outliers and remove them from pupil data 
     tmp_er = pupil_er{i};     
     stdthr = 3;
     flatthr = 0.11;
     win1 = 50:140;
     win2 = 30:120;
     show = 0;
     [outlier_idx] = pupil_OUTLIERS(tmp_er, stdthr, flatthr, win1, win2, show); 
     tmp_er(outlier_idx,:) = NaN;


    [t, h] = pupil_IRF(correct_IRFs(i).w, correct_IRFs(i).tmax, correct_IRFs(i).dip, 3000, 40 ); % calls pupil_IRF function    
    figure, plot(t ./ 1000, h); hold on 
    if i == 52
    mean_pupil= mean(pupil_er{i}) + 0.1;
    plot(tdur,  mean_pupil ./ correct_IRFs(i).peak1);
    else
    plot(tdur,  nanmean(tmp_er) ./ correct_IRFs(i).peak1);
    end
    title([correct_IRFs(i).subj_id ' IRF'])
    hold off
    saveas(gcf, [correct_IRFs(i).subj_id '_IRFs_outliers_rmvd.png'])
clear tmp_er outlier_idx
 end
 

 %% Visualise IRF for the manuscript figure 
clear all
close all
 
load(['IRFs_outliers_rmvd']);
load(['all_pupildata_eye0_rmvblinks1_mean1_prepost-500-3000ms.mat']);

for subj = 36

 colour = [44, 62, 80; 0 150 136] ./ 256;
 colour = [96, 125, 139; 0 150 136] ./ 256;

 tmp_er = pupil_er{subj};     
 
 stdthr = 3;
 flatthr = 0.11;
 win1 = 50:140;
 win2 = 30:120;
 show = 0;
 
 [outlier_idx] = pupil_OUTLIERS(tmp_er, stdthr, flatthr, win1, win2, show); 
 tmp_er(outlier_idx,:) = NaN;

    % old colours: [0.7305, 0.5373, 0.7734], [0.3653 0.2686 0.3867]
    figure,
    plot(tdur, nanmean(tmp_er) ./ irf_new(subj).peak1, 'color', colour(1,:), 'linewidth', 3); hold on;
    [t, h] = pupil_IRF(irf_new(subj).w, irf_new(subj).tmax, irf_new(subj).dip, 3000, 40 ); % calls pupil_IRF function    
    plot(t ./ 1000, h,'color', colour(2,:) , 'linewidth', 3); 
    xlabel('Feedback-locked time (s)', 'fontsize', 16);
    xticks([-1,0,1,2,3])
    ylabel('Pupil Diameter (z)', 'fontsize', 16);
    legend('Mean Pupil Response', 'PuRF', 'fontsize', 16, 'location', 'southwest');
    set(gca,'box','off'); hold off
    saveas(gcf, ['PuRF.eps'], 'epsc');
    print(gcf, ['PuRF.eps'], '-depsc');
    
    clear tmp_er outlier_idx
end 
 
 saveas(gcf, 'PuRF.png')
