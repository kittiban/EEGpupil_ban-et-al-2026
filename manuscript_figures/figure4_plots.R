#remotes::install_github('jorvlan/raincloudplots')
library(raincloudplots)

setwd("")

# import data 
data_pupil = read.csv('')

pupil_plot <- ggplot(data=data_pupil, 
                     aes(x=seq(from = -500, to = 3000, by = 25), 
                         y=mean_neg)) +
  annotate("rect", 
           xmin = 225, xmax = 3000, 
           ymin = -Inf, ymax = Inf,
           alpha = 0.5, fill = "grey") + 
  geom_ribbon(aes(ymin = data_pupil$mean_neg - data_pupil$se_neg, 
                  ymax = data_pupil$mean_neg + data_pupil$se_neg), 
              fill = "firebrick", 
              alpha = 0.5) +
  geom_line(color = "firebrick", linewidth = 1) + 
  xlab("Feedback-Locked Time (ms)") + 
  ylab("Pupil Diameter (z-scored)") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) 
#theme(text=element_text(size=16))

pupil_plot2 <- pupil_plot +
  geom_ribbon(aes(ymin = data_pupil$mean_pos - data_pupil$se_pos, 
                  ymax = data_pupil$mean_pos + data_pupil$se_pos), 
              fill = "darkseagreen", 
              alpha = 0.5) +
  geom_line(y = data_pupil$mean_pos, color = "darkseagreen", linewidth = 1)
  
  
pupil_plot2
ggsave(file="pupil_plot.svg", plot=pupil_plot2)



# raincloud of betas 
data <- read.csv('corr_data.csv')


betas_long <- data[,5:8] %>%
  pivot_longer(
    cols = c(earlyneg, earlypos, lateneg, latepos),
    names_to = "pred",
    values_to = "coeff")

betas_long$valence = "pos"
betas_long$valence[betas_long$pred == "earlyneg" | betas_long$pred == "lateneg"] <- "neg"

betas_long$pred <- recode(betas_long$pred,
                              "earlyneg" = "negearly",
                              "earlypos" = "posearly",
                              "lateneg" = "neglate",
                              "latepos" = "poslate")

betas_plot <- ggplot(betas_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  # scale_fill_manual(values = c("posearly" = "darkseagreen",
  #                              "negearly" = "firebrick", 
  #                              "poslate" = "darkseagreen", 
  #                              "neglate" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none")

betas_plot

ggsave(file="betas_plot.svg", plot=betas_plot)


data$earlyneg = data$earlyneg * -1
data$lateneg = data$lateneg * -1

## correlation plots 

# earlyneg - accuracy
early_acc <- ggplot(data, aes(x = accuracy, y = earlyneg)) +
  geom_point(colour = 'cadetblue4', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "cadetblue4", fill = "cadetblue4") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Accuracy (%)") + 
  ylab("Early Negative EEG-Pupil Coupling (Sign-Flipped)") 

early_acc

# lateneg - accuracy
late_acc <- ggplot(data, aes(x = accuracy, y = lateneg)) +
  geom_point(colour = 'salmon', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "salmon", fill = "salmon") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Accuracy (%)") + 
  ylab("Late Negative EEG-Pupil Coupling (Sign-Flipped)") 

late_acc

ggsave(file="early_acc.svg", plot=early_acc)
remotes::install_github('jorvlan/raincloudplots')
library(raincloudplots)

setwd("~/Desktop/EEG-Pupil figures/Figure4/")

# import data 
data_pupil = read.csv('pupil_data.csv')

pupil_plot <- ggplot(data=data_pupil, 
                     aes(x=seq(from = -500, to = 3000, by = 25), 
                         y=mean_neg)) +
  annotate("rect", 
           xmin = 225, xmax = 3000, 
           ymin = -Inf, ymax = Inf,
           alpha = 0.5, fill = "grey") + 
  geom_ribbon(aes(ymin = data_pupil$mean_neg - data_pupil$se_neg, 
                  ymax = data_pupil$mean_neg + data_pupil$se_neg), 
              fill = "firebrick", 
              alpha = 0.5) +
  geom_line(color = "firebrick", linewidth = 1) + 
  xlab("Feedback-Locked Time (ms)") + 
  ylab("Pupil Diameter (z-scored)") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) 
#theme(text=element_text(size=16))

pupil_plot2 <- pupil_plot +
  geom_ribbon(aes(ymin = data_pupil$mean_pos - data_pupil$se_pos, 
                  ymax = data_pupil$mean_pos + data_pupil$se_pos), 
              fill = "darkseagreen", 
              alpha = 0.5) +
  geom_line(y = data_pupil$mean_pos, color = "darkseagreen", linewidth = 1)
  
  
pupil_plot2
ggsave(file="pupil_plot.svg", plot=pupil_plot2)



# raincloud of betas 
data <- read.csv('corr_data.csv')

betas_long <- data[,5:8] %>%
  pivot_longer(
    cols = c(earlyneg, earlypos, lateneg, latepos),
    names_to = "pred",
    values_to = "coeff")

betas_long$valence = "pos"
betas_long$valence[betas_long$pred == "earlyneg" | betas_long$pred == "lateneg"] <- "neg"

betas_long$pred <- recode(betas_long$pred,
                              "earlyneg" = "negearly",
                              "earlypos" = "posearly",
                              "lateneg" = "neglate",
                              "latepos" = "poslate")

betas_plot <- ggplot(betas_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  # scale_fill_manual(values = c("posearly" = "darkseagreen",
  #                              "negearly" = "firebrick", 
  #                              "poslate" = "darkseagreen", 
  #                              "neglate" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none")

betas_plot

ggsave(file="betas_plot.svg", plot=betas_plot)


data$earlyneg = data$earlyneg * -1
data$lateneg = data$lateneg * -1

## correlation plots 

# earlyneg - accuracy
early_acc <- ggplot(data, aes(x = accuracy, y = earlyneg)) +
  geom_point(colour = 'cadetblue4', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "cadetblue4", fill = "cadetblue4") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Accuracy (%)") + 
  ylab("Early Negative EEG-Pupil Coupling (Sign-Flipped)") +
  coord_fixed(ratio = 0.5) 


early_acc

# lateneg - accuracy
late_acc <- ggplot(data, aes(x = accuracy, y = lateneg)) +
  geom_point(colour = 'salmon', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "salmon", fill = "salmon") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Accuracy (%)") + 
  ylab("Late Negative EEG-Pupil Coupling (Sign-Flipped)") +
  coord_fixed(ratio = 0.5) 

late_acc

ggsave(file="early_acc.svg", plot=early_acc)
ggsave(file="late_acc.svg", plot=late_acc)




#earlyneg - accuracy
early_exp <- ggplot(data, aes(x = exploration, y = earlyneg)) +
  geom_point(colour = 'cadetblue4', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "cadetblue4", fill = "cadetblue4") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Exploration Tendency (%)") + 
  coord_fixed(ratio = 0.5) 

early_exp

# lateneg - accuracy
late_exp <- ggplot(data, aes(x = exploration, y = lateneg)) +
  geom_point(colour = 'salmon', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "salmon", fill = "salmon") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Exploration Tendency (%)") + 
  coord_fixed(ratio = 0.75) 

late_exp

ggsave(file="early_exp.svg", plot=early_exp)
ggsave(file="late_exp.svg", plot=late_exp)

data$uncertainty = 1 - data$certainty
#earlyneg - uncertainty
early_cert <- ggplot(data, aes(x = certainty, y = earlyneg)) +
  geom_point(colour = 'cadetblue4', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "cadetblue4", fill = "cadetblue4") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Choice Probability Difference") + 
  coord_fixed(ratio = 0.5) 

early_cert


ggsave(file="early_cert.svg", plot=early_cert)

# lateneg - accuracy
late_cert <- ggplot(data, aes(x = certainty, y = lateneg)) +
  geom_point(colour = 'salmon', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "salmon", fill = "salmon") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  xlab("Choice Probability Difference") + 
  coord_fixed(ratio = 0.75) 

late_cert

ggsave(file="late_cert.svg", plot=late_cert)




