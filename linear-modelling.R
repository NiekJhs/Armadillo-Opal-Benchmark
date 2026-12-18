library(DSI)
library(DSMolgenisArmadillo)
library(DSOpal)
library(dsBaseClient)
library(ggplot2)
library(dplyr)

url_armadillo <- "http://localhost:8000"
url_opal <- "http://localhost:8880"

iterations <- 10

# Regression formula
formula <- "SepalLengthCm ~ Species"

data_armadillo <- "iris_arm"
data_opal <- "iris_opal"



# Armadillo
token <- armadillo.get_credentials(url_armadillo)

builder <- DSI::newDSLoginBuilder()

builder$append(
  server = "armadillo",
  url = armadillo_url,
  token = token@access_token,
  driver = "ArmadilloDriver",
)

# Opal
builder$append(
  server = "opal",
  url = "http://localhost:8880",
  user = "administrator",
  password = "password",
  driver = "OpalDriver"
)

# Login
logindata <- builder$build()

conns <- DSI::datashield.login(
  logins = logindata,
  assign = TRUE
)

datashield.assign.table(
  conns["armadillo"],
  symbol = "iris_arm",
  table = "linear-regression/data/Iris"
)

# Assign dataset from Opal
datashield.assign.table(
  conns["opal"],
  symbol = "iris_opal",
  table = "LinReg.Iris"
)


benchmark_server <- function(server_name, dataset, iterations, conns) {
  execution_times <- numeric(iterations)
  cat("\nBenchmarking:", server_name, "\n")
  for (i in seq_len(iterations)) {
    cat("Iteration", i, "of", iterations, "\n")
    start_time <- Sys.time()
    ds.glm(
      formula = formula,
      data = dataset,
      family = "gaussian",
      datasources = conns[server_name]
    )
    end_time <- Sys.time()
    execution_times[i] <- as.numeric(
      difftime(end_time, start_time, units = "secs"))}
  
  return(data.frame(
    Server = server_name,
    Iteration = seq_len(iterations),
    Execution_Time = execution_times))
}


results_armadillo <- benchmark_server(
  server_name = "armadillo",
  dataset = data_armadillo,
  iterations = iterations,
  conns = conns)

results_opal <- benchmark_server(
  server_name = "opal",
  dataset = data_opal,
  iterations = iterations,
  conns = conns)


# Combine results
results <- bind_rows(
  results_armadillo,
  results_opal
)

summary_results <- results %>%
  group_by(Server) %>%
  summarise(
    Mean = mean(Execution_Time),
    Median = median(Execution_Time),
    SD = sd(Execution_Time),
    Min = min(Execution_Time),
    Max = max(Execution_Time),
    .groups = "drop"
  )

print(summary_results)


# Individual execution times
p1 <- ggplot(
  results,
  aes(x = Server, y = Execution_Time, fill = Server)
) +
  geom_boxplot(alpha = 0.7) +
  geom_jitter(width = 0.1, alpha = 0.7) +
  labs(
    title = "DataSHIELD Linear Regression",
    subtitle = paste(iterations, "iterations per server"),
    x = "DataSHIELD server",
    y = "Execution time (seconds)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

print(p1)

# Mean execution times
p2 <- ggplot(
  summary_results,
  aes(x = Server, y = Mean, fill = Server)
) +
  geom_col(width = 0.6) +
  geom_errorbar(
    aes(
      ymin = pmax(0, Mean - SD),
      ymax = Mean + SD
    ),
    width = 0.2
  ) +
  labs(
    title = "Average DataSHIELD Execution Time",
    subtitle = paste(iterations, "iterations per server"),
    x = "DataSHIELD server",
    y = "Mean execution time (seconds)"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

print(p2)


DSI::datashield.logout(conns)

cat("\nBenchmark completed!\n")
