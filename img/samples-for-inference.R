library(tidyverse)
library(patchwork)

# Farben, Theme und Bausteine kommen aus _common.R (per .Rprofile geladen)


n_samples <- 1e3
sample_size <- 30
set.seed(42)

d <-
  tibble(height = rnorm(n = n_samples*sample_size,
                        mean = 172.5,
                        sd = 7),
         group = rep(x = 1:n_samples, each = sample_size))


group_means <- d %>%
  group_by(group) %>%
  summarise(mean_height = mean(height))

# Merge the group means back to the original dataframe
d <- d %>%
  left_join(group_means, by = "group")



p_samples <-
  d |>
  filter(group < 11) |>
  mutate(group = group) |>
  ggplot() +
  aes(x = height, y = group, group = group) +
  geom_violin(fill = hellgrau, color = mittelgrau) +
  geom_point(position = position_jitter(height = 0.2, width = .1), alpha = 0.5) +
  geom_point(aes(x = mean(group_means$mean_height), y = group), color = orange, size = 3) +
  ohne_gitter() +
  theme(axis.text.y = element_blank()) +
  labs(
    x = "Körpergröße (cm)",
    y = "Stichprobe",
    title = "Stichproben Körpergröße",
    caption = paste0("Umfang jeder Stichprobe: ", sample_size)
  )


#p_samples



# Display the plot
#print(p_samples)

# source: https://www.destatis.de/EN/Themes/Society-Environment/Health/Health-Status-Behaviour-Relevant-Health/Tables/liste-height-weight-body-mass-index-population-sex-age-groups.html#51240



p_etc <- ggplot() +
  xlim(0, 1) +
  ylim(0, 1) +
  theme_leer() +  # Remove all background and axes
  geom_text(aes(x = 0.5, y = 0.5, label = "etc."), size = 10)


#p_etc

p_arrow <- ggplot() +
  xlim(0, 2) +
  ylim(0, 1) +
  theme_leer() +  # Remove all background and axes
  geom_segment(aes(x = 0.5, y = 0.5, xend = 1.5, yend = 0.5),
               arrow = arrow(length = unit(0.2, "inches"), type = "closed"))
#p_arrow

#
# group_means |>
#   ggplot(aes(x = mean_height)) +
#   geom_density() +
#   geom_rug() +
#   geom_vline(xintercept = mean(group_means$mean_height))

population_mean <- 172.5
sample_mean <- mean(group_means$mean_height)
sample_sd <- sd(group_means$mean_height)

# Verteilung der Mittelwerte; mu und der Mittelwert der Mittelwerte liegen
# praktisch aufeinander, daher nur eine Linie mit beiden Werten daneben
p_all_samples <- group_means |>
  ggplot(aes(x = mean_height)) +
  geom_histogram(bins = 30) +
  geom_vline(xintercept = population_mean, linetype = "dashed",
             color = orange, linewidth = 1) +
  annotate("segment", y = -4, yend = -4,
           x = sample_mean - sample_sd, xend = sample_mean + sample_sd,
           color = blue, linewidth = 2) +
  annotate("text", x = population_mean + 1.2, y = Inf, hjust = 0, vjust = 1.2,
           label = sprintf("mu = %.1f\nMW = %.1f", population_mean, sample_mean),
           color = orange_text, fontface = "bold") +
  annotate("text", x = sample_mean + sample_sd, y = -4, hjust = -0.2,
           label = sprintf("sd = %.1f", sample_sd),
           color = blue, fontface = "bold") +
  scale_x_continuous(expand = expansion(mult = c(0.05, 0.15))) +
  scale_y_continuous(expand = expansion(mult = c(0.1, 0.05))) +
  labs(
    title = "Verteilung der Mittelwerte",
    x = "Mittlere Größe (cm)",
    y = NULL,
    caption = "Quelle: DEStatis"
  ) +
  ohne_gitter() +
  theme(axis.text.y = element_blank())


# Display the plot
#print(p_all)


layout <- "AAABCDDD"

p_infence_with_samples <- p_samples + p_etc + p_arrow + p_all_samples + plot_layout(design = layout)
#p_infence_with_samples

