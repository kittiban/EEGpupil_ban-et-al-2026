#remotes::install_github('jorvlan/raincloudplots')
library(raincloudplots)
library(tidyverse)
library(patchwork)

setwd("")
rm(list = ls())

# import data 
switch = read.csv('betas_switch_robust.csv')
vUpd = read.csv('betas_Vupd_robust.csv')
explore = read.csv('betas_explore_robust.csv')
dRT = read.csv('betas_deltaRT_robust.csv')


#### switches ####

# switch negative values
switch$betas_switch_3 = switch$betas_switch_3 * -1
switch$betas_switch_5 = switch$betas_switch_5 * -1

switches_long <- switch[,2:5] %>%
  pivot_longer(
    cols = c(betas_switch_2, betas_switch_3, betas_switch_4, betas_switch_5),
    names_to = "pred",
    values_to = "coeff")

switches_long$pred[switches_long$pred == "betas_switch_2"] <- "earlypos"
switches_long$pred[switches_long$pred == "betas_switch_3"] <- "earlyneg"
switches_long$pred[switches_long$pred == "betas_switch_4"] <- "latepos"
switches_long$pred[switches_long$pred == "betas_switch_5"] <- "lateneg"

switches_long$valence = "pos"
switches_long$valence[switches_long$pred == "earlyneg" | switches_long$pred == "lateneg"] <- "neg"

switches_long$pred <- recode(switches_long$pred,
                              "earlyneg" = "negearly",
                              "earlypos" = "posearly",
                              "lateneg" = "neglate",
                              "latepos" = "poslate")

switch_plot <- ggplot(switches_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none", 
        plot.title = element_text(hjust = 0.5, size = 13, face = "bold"),
        axis.text = element_text(size = 13)) + 
  xlab(" ") +
  labs(title = "Switches") + 
  ylab("Regression Coefficients") +
  scale_x_discrete(label = c("Early Negative", "Late Negative", "Early Positive", "Late Positive")) +
  theme(text = element_text(size = 13)) +
  coord_cartesian(ylim = c(NA, 1))

switch_plot

ggsave(file="betas_switches.svg", plot=switch_plot)


#### exploration ####

# switch negative values
explore$betas_explore_3 = explore$betas_explore_3 * -1
explore$betas_explore_5 = explore$betas_explore_5 * -1

explore_long <- explore[,2:5] %>%
  pivot_longer(
    cols = c(betas_explore_2, betas_explore_3, betas_explore_4, betas_explore_5),
    names_to = "pred",
    values_to = "coeff")

explore_long$pred[explore_long$pred == "betas_explore_2"] <- "earlypos"
explore_long$pred[explore_long$pred == "betas_explore_3"] <- "earlyneg"
explore_long$pred[explore_long$pred == "betas_explore_4"] <- "latepos"
explore_long$pred[explore_long$pred == "betas_explore_5"] <- "lateneg"

explore_long$valence = "pos"
explore_long$valence[explore_long$pred == "earlyneg" | explore_long$pred == "lateneg"] <- "neg"

explore_long$pred <- recode(explore_long$pred,
                             "earlyneg" = "negearly",
                             "earlypos" = "posearly",
                             "lateneg" = "neglate",
                             "latepos" = "poslate")


explore_plot <- ggplot(explore_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none", 
        plot.title = element_text(hjust = 0.5, size = 13, face = "bold"),
        axis.text = element_text(size = 13)) + 
  xlab(" ") +
  labs(title = "Exploration") + 
  ylab("Regression Coefficients") +
  scale_x_discrete(label = c("Early Negative", "Late Negative", "Early Positive", "Late Positive")) +
  theme(text = element_text(size = 13)) +
  coord_cartesian(ylim = c(NA, 1))

explore_plot

ggsave(file="betas_explore.svg", plot=explore_plot)






#### Value Updates ####

# switch negative values
vUpd$betas_Vupd_3 = vUpd$betas_Vupd_3 * -1
vUpd$betas_Vupd_5 = vUpd$betas_Vupd_5 * -1

vUpd_long <- vUpd[,2:5] %>%
  pivot_longer(
    cols = c(betas_Vupd_2, betas_Vupd_3, betas_Vupd_4, betas_Vupd_5),
    names_to = "pred",
    values_to = "coeff")

vUpd_long$pred[vUpd_long$pred == "betas_Vupd_2"] <- "earlypos"
vUpd_long$pred[vUpd_long$pred == "betas_Vupd_3"] <- "earlyneg"
vUpd_long$pred[vUpd_long$pred == "betas_Vupd_4"] <- "latepos"
vUpd_long$pred[vUpd_long$pred == "betas_Vupd_5"] <- "lateneg"

vUpd_long$valence = "pos"
vUpd_long$valence[vUpd_long$pred == "earlyneg" | vUpd_long$pred == "lateneg"] <- "neg"

vUpd_long$pred <- recode(vUpd_long$pred,
                            "earlyneg" = "negearly",
                            "earlypos" = "posearly",
                            "lateneg" = "neglate",
                            "latepos" = "poslate")


vUpd_plot <- ggplot(vUpd_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none", 
        plot.title = element_text(hjust = 0.5, size = 13, face = "bold"),
        axis.text = element_text(size = 13)) + 
  xlab(" ") +
  labs(title = "Value Updating") + 
  ylab("Regression Coefficients") +
  scale_x_discrete(label = c("Early Negative", "Late Negative", "Early Positive", "Late Positive")) +
  theme(text = element_text(size = 13)) +
  coord_cartesian(ylim = c(-0.3, 0.5))

vUpd_plot

ggsave(file="betas_vUpd.svg", plot=vUpd_plot)







#### delta RT ####

# switch negative values
dRT$betas_Vupd_3 = dRT$betas_dRT_3 * -1
dRT$betas_Vupd_5 = dRT$betas_dRT_5 * -1

dRT_long <- dRT[,2:5] %>%
  pivot_longer(
    cols = c(betas_dRT_2, betas_dRT_3, betas_dRT_4, betas_dRT_5),
    names_to = "pred",
    values_to = "coeff")

dRT_long$pred[dRT_long$pred == "betas_dRT_2"] <- "earlypos"
dRT_long$pred[dRT_long$pred == "betas_dRT_3"] <- "earlyneg"
dRT_long$pred[dRT_long$pred == "betas_dRT_4"] <- "latepos"
dRT_long$pred[dRT_long$pred == "betas_dRT_5"] <- "lateneg"

dRT_long$valence = "pos"
dRT_long$valence[dRT_long$pred == "earlyneg" | dRT_long$pred == "lateneg"] <- "neg"

dRT_long$pred <- recode(dRT_long$pred,
                         "earlyneg" = "negearly",
                         "earlypos" = "posearly",
                         "lateneg" = "neglate",
                         "latepos" = "poslate")


dRT_plot <- ggplot(dRT_long, aes(x = pred, y = coeff, colour = valence)) +
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, alpha = 0.8) +
  geom_boxplot(width = .1, outlier.shape = NA, alpha = 0.8) +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .8) +
  scale_color_manual(values = c("pos" = "darkseagreen", "neg" = "firebrick")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(), 
        legend.position = "none", 
        plot.title = element_text(hjust = 0.5, size = 13, face = "bold"),
        axis.text = element_text(size = 13)) + 
  xlab(" ") +
  labs(title = "RT Change") + 
  ylab("Regression Coefficients") +
  scale_x_discrete(label = c("Early Negative", "Late Negative", "Early Positive", "Late Positive")) +
  theme(text = element_text(size = 13)) +
  coord_cartesian(ylim = c(-0.5, 0.5))

dRT_plot

ggsave(file="betas_dRT.svg", plot=dRT_plot)


## all plots in the same figure
plots4 <- (switch_plot + explore_plot + vUpd_plot + dRT_plot) + 
  plot_layout(nrow = 2, ncol = 2)

ggsave(
  filename = "4_beta_plots.png",
  plot = plots4,
  width = 12,
  height = 10,
  units = "in",
  dpi = 300,
  bg = "white"   # Prevents transparent background issues with theme_minimal()
)

ggsave(
  filename = "4_beta_plots.svg",
  plot = plots4,
  width = 12,
  height = 10,
  units = "in",
  dpi = 300,
  bg = "white"   # Prevents transparent background issues with theme_minimal()
)



