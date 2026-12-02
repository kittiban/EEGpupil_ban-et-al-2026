#remotes::install_github('jorvlan/raincloudplots')
library(raincloudplots)

setwd("")

# import data 
data = read.csv('')

# histogram 
hist_plot <- ggplot(data, aes(x=latency, color=comp)) +
  geom_histogram(fill="white", position="identity", size=0.75) +
  scale_fill_manual("lightblue3", "mistyrose3") + 
  #scale_color_brewer(palette="Accent") + 
  theme_minimal()+theme(legend.position="right") + 
  labs(title = "Component Onset Times",
       x = 'Feedback-Locked Time (ms)', 
       y = NULL) + 
  guides(color=guide_legend("Component")) + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  ggeasy::easy_center_title()

hist_plot





## separate histograms for each components
data_early <- data %>% filter(comp == "early")
data_late <- data %>% filter(comp == "late")

hist_early <- ggplot(data_early, aes(x=latency)) +
  geom_histogram(colour = "cadetblue4", fill= "cadetblue4", position="stack", size=0.75, alpha = 0.5, binwidth = 12) +
  labs(title = "Early Component Onset Times",
       x = 'Feedback-Locked Time (ms)', 
       y = NULL) + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  ggeasy::easy_center_title() +
  scale_x_continuous(limits = c(100, 600),           # Sets the axis range from 50 to 250
                     breaks = c(100, 200, 300, 400, 500, 600)) +
  scale_y_continuous(limits = c(0, 10),           # Sets the axis range from 50 to 250
                     breaks = c(5, 10))

hist_early

hist_late <- ggplot(data_late, aes(x=latency)) +
  geom_histogram(colour = "salmon", fill= "salmon", position="stack", size=0.75, alpha = 0.5, binwidth = 12) +
  labs(title = "Late Component Onset Times",
       x = 'Feedback-Locked Time (ms)', 
       y = NULL) + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  ggeasy::easy_center_title() +
  scale_x_continuous(limits = c(100, 600),           # Sets the axis range from 50 to 250
                     breaks = c(100, 200, 300, 400, 500, 600)) +
  scale_y_continuous(limits = c(0, 10),           # Sets the axis range from 50 to 250
                     breaks = c(5, 10))

hist_late

ggsave(file="hist_early.svg", plot=hist_early)
ggsave(file="hist_late.svg", plot=hist_late)


## Az plot
data_Az <- read.csv("Az_plot_data.csv")

Az_plot <- ggplot(data=data_Az, aes(x=offset, y=mean_Az)) +
  geom_hline(yintercept = 0.5982, color="grey30", linetype = "dashed", linewidth=0.5)+
  annotate("text", x = -75, y = 0.605, label="p < 0.01", colour = 'grey30') + 
  geom_ribbon(aes(ymin = data_Az$mean_Az - data_Az$se_Az, 
                  ymax = data_Az$mean_Az + data_Az$se_Az), 
              fill = "azure4", 
              alpha = 0.5) +
  geom_line(color = "azure4", linewidth = 1) + 
  xlab("Feedback-Locked Time (ms)") + 
  ylab("Discriminator Performance(Az)") +
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) 
  #theme(text=element_text(size=16))

Az_plot
ggsave(file="Az_plot.svg", plot=Az_plot)


## components broken down by PE magnitude
data_PE = read.csv("comp_PEs.csv")

early_long <- data_PE[,1:4] %>%
  pivot_longer(
    cols = c(early_highneg, early_lowneg, early_lowpos, early_highpos),
    names_to = "Category",
    values_to = "Value"
  )

late_long <- data_PE[,5:8] %>%
  pivot_longer(
    cols = c(late_highneg, late_lowneg, late_lowpos, late_highpos),
    names_to = "Category",
    values_to = "Value"
  )

early_long$Category <- recode(early_long$Category,
                    "early_highneg" = "neg1high",
                    "early_lowneg" = "neg2low",
                    "early_lowpos" = "pos1low",
                    "early_highpos" = "pos2high")


late_long$Category <- recode(late_long$Category,
                              "late_highneg" = "neg1high",
                              "late_lowneg" = "neg2low",
                              "late_lowpos" = "pos1low",
                              "late_highpos" = "pos2high")

early_PEs <- ggplot(early_long, aes(Category, Value)) + 
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, point_colour = "cadetblue4", fill = "cadetblue4") + 
  scale_fill_manual(values = c("cadetblue4")) +
  geom_boxplot(width = .1, outlier.shape = NA, colour = "cadetblue4") +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .5, colour = "cadetblue4" ) +
  labs(x = NULL, y = "Discriminator Value",title = "Early Component") + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  ggeasy::easy_center_title()
  
early_PEs



late_PEs <- ggplot(late_long, aes(Category, Value)) + 
  geom_hline(yintercept = 0, color="grey30", linetype = "dotted", linewidth=0.3)+
  ggdist::stat_halfeye(adjust = .5, width = .3, .width = 0, 
                       justification = -.3, point_colour = "salmon", fill = "salmon") + 
  scale_fill_manual(values = c("salmon")) +
  geom_boxplot(width = .1, outlier.shape = NA, colour = "salmon") +
  gghalves::geom_half_point(side = "l", range_scale = .4, alpha = .5, colour = "salmon" ) +
  labs(x = NULL, y = "Discriminator Value",title = "Late Component") + 
  theme_bw() + 
  theme(axis.line = element_line(colour = "black"),
        panel.grid.major = element_blank(),
        panel.grid.minor = element_blank(),
        panel.border = element_blank(),
        panel.background = element_blank()) +
  ggeasy::easy_center_title()

late_PEs

ggsave(file="early_PEs.svg", plot=early_PEs)
ggsave(file="late_PEs.svg", plot=late_PEs)


