% model & events & allYs files have the no choice % missing trials removed 
% pupil data has the pupil outlier trials removed 
clear all
close all

pupil_path = [''];
regressor_path = [''];
groupfiles_path = [''];
model_path = [''];

load([groupfiles_path, 'allYs_nobaseline_corr']);
load([groupfiles_path, 'ALL_peak_latencies_nobaseline_corr']);
load([groupfiles_path, 'allevents_for_GLM']);
load([model_path, 'RLdyna_model']);
load([pupil_path, 'ALL_gazedata_eye0_rmvblinks1.mat']);


% participants
 sub_id = [{}];

for sidx = 1:length(sub_id)
   
   fprintf('Creating regressors for subject: %d...\n',sidx); 
   
  % prepare regressors
   tfdbk = events(sidx).tfdbk;
   tstim = events(sidx).tstim;
   outcm = events(sidx).outcm;
   tresp = events(sidx).tresp;
   RTs = events(sidx).rts;
      
   % to get no choice trials only that are removed from Y data and model data
   events_LDA = load([groupfiles_path, 'allevents']);
   events_LDA = events_LDA.events;
   
   nchid = sort(events_LDA(sidx).nchid); % find those that are marked -1
   
   % construct full file
   full_trials = ones(1, [length(model(sidx).pe) + length(nchid)]);
   full_trials(events(sidx).nchid) = 0;
   full_trials(nchid) = [];
   good_trials = find(full_trials == 1); % good trials within MODEL & Ys

   clear nchid full_trials
   
   % get rid of these trials from the vector of trials to be removed 
   all_PEs = model(sidx).pe; 
   PEs = all_PEs(good_trials);

   static_PEs = model(sidx).pe_static; 
   PEs_static = static_PEs(good_trials);
   
   all_LRs = model(sidx).at;
   LR = all_LRs(good_trials);
   
   all_Ys = allYs(sidx).YY;
   Ys = all_Ys(:,good_trials);
   
   % index of positive and negative outcome
   pos_idx = find(outcm==1);
   neg_idx = find(outcm==0);
   
   % surprise (abs(PE)) values
   surp = abs(PEs)';
   surp_static = abs(PEs_static)';

   % learning rate values at trial t
   lrate = LR';
  
   % learning rate values at trial t+1
   lrate_next = [0; LR(2:end)]';
   
   % get all Ys
   Ye = Ys(tE_idx(sidx),:);
   Yl = Ys(tL_idx(sidx),:);
   
   % idx times for stimulus, response, and feedback
   stim_idx = pupil_glm_all(sidx).tstim;
   resp_idx = pupil_glm_all(sidx).tresp;
   fdbk_idx = pupil_glm_all(sidx).tfdbk;

   
   % write regressor files

   % positive feedback valence
   fid = fopen([regressor_path sub_id{sidx} '_posfeedback_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%d\n',[pupil_glm_all(sidx).tfdbk(pos_idx); ones(1,length(pos_idx)); ones(1,length(pos_idx))]);
   fclose(fid);
   
   % positive feedback valence
   fid = fopen([regressor_path sub_id{sidx} '_negfeedback_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%d\n',[pupil_glm_all(sidx).tfdbk(neg_idx); ones(1,length(neg_idx)); ones(1,length(neg_idx))]);
   fclose(fid);
   
   % stimulus onset 
   fid = fopen([regressor_path sub_id{sidx} '_tstim_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%d\n',[stim_idx; ones(1,length(stim_idx)); ones(1,length(stim_idx))]);
   fclose(fid);
   
   % response onset / ISI
   fid = fopen([regressor_path sub_id{sidx} '_tresp_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%d\n',[resp_idx; ones(1,length(resp_idx)); ones(1,length(resp_idx))]);
   fclose(fid);
   
   % feedback onset
   fid = fopen([regressor_path sub_id{sidx} '_tfdbk_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%d\n',[fdbk_idx; ones(1,length(fdbk_idx)); ones(1,length(fdbk_idx))]);
   fclose(fid);
   
   % early+ Ys 
   fid = fopen([regressor_path sub_id{sidx} '_early+_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx(pos_idx); ones(1,length(pos_idx)); Ye(pos_idx)]);
   fclose(fid);
   
   % early- Ys 
   fid = fopen([regressor_path sub_id{sidx} '_early-_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx(neg_idx); ones(1,length(neg_idx)); Ye(neg_idx)]);
   fclose(fid);
   
   % late+ Ys 
   fid = fopen([regressor_path sub_id{sidx} '_late+_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx(pos_idx); ones(1,length(pos_idx)); Yl(pos_idx)]);
   fclose(fid);
   
   % late- Ys 
   fid = fopen([regressor_path sub_id{sidx} '_late-_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx(neg_idx); ones(1,length(neg_idx)); Yl(neg_idx)]);
   fclose(fid);
   
   % abs(PE)/surprise at feedback onset
   fid = fopen([regressor_path sub_id{sidx} '_surp_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx; ones(1,length(fdbk_idx)); surp]);
   fclose(fid);

   % abs(PE)/surprise at feedback onset
   fid = fopen([regressor_path sub_id{sidx} '_surp_static_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx; ones(1,length(fdbk_idx)); surp_static]);
   fclose(fid);

   % learning rate at feedback onset
   fid = fopen([regressor_path sub_id{sidx} '_lrate_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx; ones(1,length(fdbk_idx)); lrate]);
   fclose(fid);
   
   % learning rate at t+1 (at feedback onset for trial t)
   fid = fopen([regressor_path sub_id{sidx} '_lrate_next_new.txt'],'wt');
   fprintf(fid,'%d\t%d\t%6.5f\n',[fdbk_idx; ones(1,length(fdbk_idx)); lrate_next]);
   fclose(fid);
   
   trials_to_keep{sidx} = good_trials; % good trial indices for Ys and model structures
   
   % test if RL model has the same number of trials excluded as LDA 
   if length(events_LDA(sidx).tfdbk) ~= length(model(sidx).V)
       disp(['Not the same trials for model & LDA for' subj_id{sidx}])
   end 
   
   clear outcm RTs nchid good_trials all_PEs PEs static_PEs PEs_static surp_static all_LR LRs all_Ys Ys
   clear stim_idx resp_idx fdbk_idx rts pos_idx neg_idx surp lrate lrate_next Ye Yl
end

save('trials_Ys_model', 'trials_to_keep');

fprintf('Done!\n');