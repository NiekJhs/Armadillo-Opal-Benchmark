library(dplyr)
library(ggplot2)
speed_ds_base <- read_csv("scripts/benchmark/results/speed_ds_base.csv")

temp <- speed_ds_base %>% 
  filter(fn == "glmSLMADS.assign")


glm_data <- temp %>%
  group_by(backend) %>%
  summarise(execution_speed = mean(compute_ms, na.rm = TRUE))

ggplot(glm_data, aes(x=backend, y=execution_speed)) + 
  geom_bar(stat = "identity") +
  coord_flip()