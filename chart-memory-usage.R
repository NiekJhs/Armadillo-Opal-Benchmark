library(ggplot2)
library(readr)
library(stringr)

docker_memory_usage <- read_csv("docker_memory_usage.csv")

docker_memory_usage$timestamp <- as.POSIXct(
  docker_memory_usage$timestamp,
  format = "%Y-%m-%d %H:%M:%S"
)

# Convert memory values to MiB
convert_to_mib <- function(x) {
  waarde <- as.numeric(gsub("[^0-9.]", "", x))
  
  unit <- sub("[0-9.]", "", x)
  unit <- trimws(unit)
  
  multiplier <- ifelse(
    grepl("GiB|GB", unit), 1024,
    ifelse(grepl("KiB|KB", unit), 1 / 1024, 1)
  )
  waarde * multiplier
}

#Shorten container name
docker_memory_usage$container_name <- sub(
  "^.*-([^-]+)-[0-9]+$",
  "\\1",
  docker_memory_usage$container_name
)
docker_memory_usage$memory_mib <- convert_to_mib(docker_memory_usage$memory_usage)

# Plot memory usage over time
p <- ggplot(
  docker_memory_usage,
  aes(x = timestamp, y = memory_mib, color = container_name)
) +
  geom_line(linewidth = 0.8) +
  labs(title = "Docker Container Memory Usage", x = "Time",
    y = "Memory usage (MiB)", color = "Container"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(
      face = "bold", size = 16),
    legend.position = "bottom"
  )

print(p)

