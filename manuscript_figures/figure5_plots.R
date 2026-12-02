setwd("")

DICs = as.data.frame(c(450, 710, 438)) # start from 1500 so -1500
DICs$model = as.factor(c("0", "0", "1"))

DICs <- DICs %>%
  rename("DIC"= "c(450, 710, 438)")

DIC_plot <- ggplot(DICs, aes(x = c(200, 400, 600), y = DIC, fill = model)) + 
  geom_col( position = "stack", width = 150) + 
  scale_fill_manual(values = c("0" = "azure4", "1" = "hotpink3")) + 
  coord_flip() +
  labs(x = 'DIC', 
       y = 'Models') + 
  coord_fixed(0.75) + 
  scale_y_continuous(breaks = c(0, 500), labels = c("1500", "2000")) +
  scale_x_continuous(breaks = c(200, 400, 600), 
                     labels = c("Model 1", "Model 2", "Model 3")) +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank(),
        legend.position = "none") 

DIC_plot


ggsave(file="DICs.svg", plot=DIC_plot)


# import data 
data = read.csv('')

data_observed <- filter(data, type == "observed")
data_observed$rt[data_observed$response == 0] = data_observed$rt * -1 # sign flip for wrong response
data_observed$response = as.factor(data_observed$response)

data_pred <- filter(data, type == "simulated")
data_pred$response = as.factor(data_pred$response)

data_obs_pos <- filter(data_observed, response == "1")
data_obs_neg <- filter(data_observed, response == "0")
data_pred_pos <- filter(data_pred, response == "1")
data_pred_neg <- filter(data_pred, response == "0")

dist_plot <- ggplot(data_observed, aes(x=rt, fill = response)) + 
  geom_histogram(aes(y = after_stat(density), 
                                    group = 1), 
                     position="identity", bins = 150, alpha = 0.6) + 
  scale_fill_manual(values = c("0" = "firebrick", "1" = "darkseagreen")) 

dist_plot


dist_plot2 <- dist_plot + 
  geom_density(data = data_pred, trim = TRUE,
               aes(x=rt, group = 1, color = response), alpha = 0, size = 1.2) +
  scale_color_manual(values = c("0" = "firebrick", "1" = "darkseagreen")) +  
  labs(x = 'RT (s)', 
       y = 'Probability Density') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_x_continuous(limits = c(-1.5, 1.5), breaks = c(-1, -0.5, 0, 0.5, 1)) +
  theme(legend.position = "bottom")

dist_plot2

ggsave(file="density_plots.svg", plot=dist_plot2)

# dist plot
desired_max <- 0.67
obs_pos_nor <- hist_data %>%
  mutate(normalized_y = (density / max(density)) * desired_max)

d_plot <- ggplot(data_obs_pos, aes(x=rt, y = normalized_value)) + 
  geom_histogram(aes(y = after_stat(density)), 
                 position="identity", bins = 150, alpha = 0.6) + 
  scale_fill_manual(values = c("0" = "firebrick", "1" = "darkseagreen")) 

dist_plot




## probability quintiles
obs_upper = c(0.433000, 0.511000, 0.574000, 0.664000, 0.836000)
obs_lower = c(0.423000, 0.507000, 0.580000, 0.675000, 0.878900)

sim_upper = c(0.402275, 0.513321, 0.603775, 0.696864, 0.869416)
sim_lower = c(0.408393, 0.519239, 0.609275, 0.704086, 0.879853)

std_upper = c(0.067128, 0.073371,	0.077946, 0.087694, 0.134375)
std_lower = c(0.068840, 0.076416, 0.081855, 0.094246, 0.143821)

quin_data <- data.frame(c(0.1, 0.3, 0.5, 0.7, 0.9),
                        obs_upper, obs_lower, 
                        sim_upper, sim_lower,
                        std_upper, std_lower)
colnames(quin_data)[1] <- "quintiles"

upper_plot <- ggplot(quin_data, 
                     aes(x = quintiles, y = obs_upper)) + 
  geom_point(size = 3, colour = "darkseagreen") + 
  geom_line(data = quin_data, 
            aes(x = quintiles, y = sim_upper), 
            colour = "darkseagreen") + 
  geom_ribbon(aes(ymin = quin_data$sim_upper - quin_data$std_upper, 
                  ymax = quin_data$sim_upper + quin_data$std_upper), 
              fill = "darkseagreen", alpha = 0.35) +
  labs(x = 'RT Quintiles', 
       y = 'RT (s)') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_x_continuous(limits = c(0.1, 0.9),
                     breaks = c(0.10, 0.3, 0.5, 0.7, 0.9)) +
  scale_y_continuous(breaks = c(0.4, 0.6, 0.8, 1))


upper_plot
ggsave(file="upper_plot.svg", plot=upper_plot)


lower_plot <- ggplot(quin_data, 
                     aes(x = quintiles, y = obs_lower)) + 
  geom_point(size = 3, colour = "firebrick") + 
  geom_line(data = quin_data, 
            aes(x = quintiles, y = sim_lower), 
            colour = "firebrick") + 
  geom_ribbon(aes(ymin = quin_data$sim_lower - quin_data$std_lower, 
                  ymax = quin_data$sim_lower + quin_data$std_lower), 
              fill = "firebrick", alpha = 0.35) +
  labs(x = 'RT Quintiles', 
       y = 'RT (s)') + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  scale_x_continuous(limits = c(0.1, 0.9),
                     breaks = c(0.10, 0.3, 0.5, 0.7, 0.9)) + 
  scale_y_continuous(breaks = c(0.4, 0.6, 0.8, 1))

lower_plot
ggsave(file="lower_plot.svg", plot=lower_plot)


