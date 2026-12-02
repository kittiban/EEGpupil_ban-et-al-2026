setwd("")

# import data 
data = read.csv('coeff_data_models_va.csv')

data$v_EN = data$v_EN * -1
data$v_LN = data$v_LN * -1

data$a_EN = data$a_EN * -1
data$a_LN = data$a_LN * -1

# DRIFT 
drift_early <- ggplot(data, aes(x = v_EN)) + 
  geom_vline(xintercept = 0, color="grey30", linetype = "dotted", linewidth=0.5)+
  geom_density(trim = TRUE, 
               fill = "firebrick", colour = "firebrick", 
               alpha = 0.5, size = 1.2) + 
  geom_density(data = data, aes(x = v_EP),
               trim = TRUE,
               fill = "darkseagreen", colour = "darkseagreen", 
               alpha = 0.5, size = 1.2) + 
  labs(x = 'Drift Rate ~ Early Components', 
     y = 'Probability Density') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_y_continuous(limits = c(0, 13), breaks = c(5, 10)) +
  scale_x_continuous(limits = c(-0.3, 0.4))
  
drift_early

ggsave(file="drift_early.svg", plot=drift_early)



drift_late <- ggplot(data, aes(x = v_LN)) + 
  geom_vline(xintercept = 0, color="grey30", linetype = "dotted", linewidth=0.5)+
  geom_density(trim = TRUE, 
               fill = "firebrick", colour = "firebrick", 
               alpha = 0.5, size = 1.2) + 
  geom_density(data = data, aes(x = v_LP),
               trim = TRUE,
               fill = "darkseagreen", colour = "darkseagreen", 
               alpha = 0.5, size = 1.2) + 
  labs(x = 'Drift Rate ~ Late Components', 
       y = 'Probability Density', 
       color = 'Component') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_y_continuous(limits = c(0, 13), breaks = c(5, 10)) +
  scale_x_continuous(limits = c(-0.3, 0.4))

drift_late


ggsave(file="drift_late.svg", plot=drift_late)



# BOUNDARY
bound_early <- ggplot(data, aes(x = a_EN)) + 
  geom_vline(xintercept = 0, color="grey30", linetype = "dotted", linewidth=0.5)+
  geom_density(trim = TRUE, 
               fill = "firebrick", colour = "firebrick", 
               alpha = 0.5, size = 1.2) + 
  geom_density(data = data, aes(x = a_EP),
               trim = TRUE,
               fill = "darkseagreen", colour = "darkseagreen", 
               alpha = 0.5, size = 1.2) + 
  labs(x = 'Boundary Separation ~ Early Components', 
       y = 'Probability Density') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_y_continuous(limits = c(0, 80), breaks = c(40, 80)) +
  scale_x_continuous(limits = c(-0.018, 0.04), breaks = c(0, 0.02))

bound_early

ggsave(file="bound_early.svg", plot=bound_early)



bound_late <- ggplot(data, aes(x = a_LN)) + 
  geom_vline(xintercept = 0, color="grey30", linetype = "dotted", linewidth=0.5)+
  geom_density(trim = TRUE, 
               fill = "firebrick", colour = "firebrick", 
               alpha = 0.5, size = 1.2) + 
  geom_density(data = data, aes(x = a_LP),
               trim = TRUE,
               fill = "darkseagreen", colour = "darkseagreen", 
               alpha = 0.5, size = 1.2) + 
  labs(x = 'Boundary Separation ~ Late Components', 
       y = 'Probability Density', 
       color = 'Component') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_y_continuous(limits = c(0, 80), breaks = c(40, 80)) +
  scale_x_continuous(limits = c(-0.018, 0.04), breaks = c(0, 0.02))

bound_late

ggsave(file="bound_late.svg", plot=bound_late)


## Correlations
indi_data = read.csv("indi_reg_coefs_HDDM.csv")
corr_data <- read.csv("")

indi_data$earlyneg <- corr_data$earlyneg
indi_data$lateneg <- corr_data$lateneg

indi_data = indi_data * -1

early_plot <- ggplot(indi_data, aes(x = v_earlyneg, y = earlyneg)) +
  geom_point(colour = 'cadetblue4', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "cadetblue4", fill = "cadetblue4") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  labs(x = "Drift Rate ~ Early Negative EEG", 
       y = "Early Negative EEG-pupil Coupling") +
  scale_y_continuous(limits = c(-0.3, 0.3), breaks = c(-0.2, 0, 0.2)) +
  scale_x_continuous(limits = c(-0.275, 0.075), breaks = c(-0.2, -0.1, 0)) + 
  coord_fixed(0.5)

early_plot
ggsave(file="earlyneg_corrs.svg", plot=early_plot)


late_plot <- ggplot(indi_data, aes(x = v_lateneg, y = lateneg)) +
  geom_point(colour = 'salmon', size = 2) +
  geom_smooth(
    method = "lm", se = TRUE, colour = "salmon", fill = "salmon") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) + 
  labs(x = "Drift Rate ~ Late Negative EEG", 
       y = "Late Negative EEG-pupil Coupling") +
  scale_y_continuous(limits = c(-0.3, 0.3), breaks = c(-0.2, 0, 0.2)) +
  scale_x_continuous(limits = c(-0.275, 0.075), breaks = c(-0.2, -0.1, 0)) + 
  coord_fixed(0.5)

late_plot

ggsave(file="latneg_corrs.svg", plot=late_plot)
