#remotes::install_github('jorvlan/raincloudplots')
library(raincloudplots)

setwd("")

# import data 
data = read.csv('')

# accuracy plot
df_acc <- data_1x1(
  array_1 = data$acc_pos,
  array_2 = data$acc_neg,
  jit_distance = .09,
  jit_seed = 321)

raincloud_acc <- raincloud_1x1_repmes(
  data = df_acc,
  colors = (c('darkseagreen', 'firebrick')),
  fills = (c('darkseagreen', 'firebrick')),
  line_color = 'gray',
  line_alpha = .3,
  size = 1,
  alpha = .6,
  align_clouds = FALSE) +
  
  scale_x_continuous(breaks=c(1,2), labels=c("Positive Feedback", "Negative Feedback"), limits=c(0, 3)) +
  xlab("") + 
  ylab("Accuracy (%)") +
  theme_classic()

raincloud_acc
ggsave(file="raincloud_acc.svg", plot=raincloud_acc)


# RT plot
df_rt <- data_1x1(
  array_1 = data$RT_pos,
  array_2 = data$RT_neg,
  jit_distance = .09,
  jit_seed = 321)

raincloud_rt <- raincloud_1x1_repmes(
  data = df_rt,
  colors = (c('darkseagreen', 'firebrick')),
  fills = (c('darkseagreen', 'firebrick')),
  line_color = 'gray',
  line_alpha = .3,
  size = 1,
  alpha = .6,
  align_clouds = FALSE) +
  
  scale_x_continuous(breaks=c(1,2), labels=c("Positive Feedback", "Negative Feedback"), limits=c(0, 3)) +
  xlab("") + 
  ylab("RT (ms)") +
  theme_classic()

raincloud_rt
ggsave(file="raincloud_rt.svg", plot=raincloud_rt)



# switches
df_switch <- data_1x1(
  array_1 = data$switches_pos,
  array_2 = data$switches_neg,
  jit_distance = .09,
  jit_seed = 321)

raincloud_switch <- raincloud_1x1_repmes(
  data = df_switch,
  colors = (c('darkseagreen', 'firebrick')),
  fills = (c('darkseagreen', 'firebrick')),
  line_color = 'gray',
  line_alpha = .3,
  size = 1,
  alpha = .6,
  align_clouds = FALSE) +
  
  scale_x_continuous(breaks=c(1,2), labels=c("Positive Feedback", "Negative Feedback"), limits=c(0, 3)) +
  xlab("") + 
  ylab("Switches (%)") +
  theme_classic()

raincloud_switch
ggsave(file="raincloud_switch.svg", plot=raincloud_switch)

# value updating
df_Vupd <- data_1x1(
  array_1 = data$Vupd_pos,
  array_2 = data$Vupd_neg,
  jit_distance = .09,
  jit_seed = 321)

raincloud_Vupd <- raincloud_1x1_repmes(
  data = df_Vupd,
  colors = (c('darkseagreen', 'firebrick')),
  fills = (c('darkseagreen', 'firebrick')),
  line_color = 'gray',
  line_alpha = .3,
  size = 1,
  alpha = .6,
  align_clouds = FALSE) +
  
  scale_x_continuous(breaks=c(1,2), labels=c("Positive Feedback", "Negative Feedback"), limits=c(0, 3)) +
  xlab("") + 
  ylab("Value Update of the Chosen Option") +
  theme_classic()

raincloud_Vupd
ggsave(file="raincloud_Vupd.svg", plot=raincloud_Vupd)


acc_locked = read.csv('accuracy_locked.csv')
mean_accL = colMeans(acc_locked)
sd_accL = apply(acc_locked, 2, sd)
sd_accL = sd_accL / sqrt(48)
accL_data = data.frame(c(-10:10), mean_accL, mean_accL-sd_accL, mean_accL+sd_accL)
rownames(accL_data) <- NULL
colnames(accL_data) <- c('trial', 'mean_acc', 'lower_sd', 'upper_sd')


accLocked_plot <- ggplot(data=accL_data, aes(x=trial, y=mean_acc)) +
  geom_ribbon(aes(ymin = accL_data$lower_sd, ymax = accL_data$upper_sd), fill = "azure3", alpha = 0.5) +
  geom_vline(xintercept = 0, color="cadetblue4", linetype = "dashed", linewidth=0.5)+
  geom_line(color = "hotpink3", linewidth = 1) + 
  xlab("Trials (Reversal-Locked)") + 
  ylab("Accuracy (%)") + 
  #geom_text(aes(x=0, label="\nReversal", y=70), colour="cadetblue4", angle=90,text=element_text(size=12)) + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) 

accLocked_plot

ggsave(file="accuracy_revLocked.svg", plot=accLocked_plot)
