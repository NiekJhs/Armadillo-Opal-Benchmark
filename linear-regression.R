# Libraries
library(DSI)
library(DSOpal)
library(DSMolgenisArmadillo)
library(MolgenisArmadillo)
library(dsBaseClient)

# Armadillo
armadillo_url <- "http://localhost:8000"

token <- armadillo.get_credentials(armadillo_url)

builder <- DSI::newDSLoginBuilder()

# Armadillo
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

# Build login configuration
logindata <- builder$build()

conns <- DSI::datashield.login(
  logins = logindata
)


# Armadillo
DSI::datashield.assign.table(
  conns["armadillo"],
  symbol = "iris_arm",
  table = "linear-regression/data/Iris"
)

# Opal
DSI::datashield.assign.table(
  conns["opal"],
  symbol = "iris_opal",
  table = "LinReg.Iris"
)
# Linear regression
# Time Armadillo analysis
time_arm <- system.time({
  mod_arm <- ds.glm(
    formula = "SepalLengthCm ~ Species",
    data = "iris_arm",
    family = "gaussian",
    datasources = conns["armadillo"]
  )
})

# Time Opal analysis
time_opal <- system.time({
  mod_opal <- ds.glm(
    formula = "SepalLengthCm ~ Species",
    data = "iris_opal",
    family = "gaussian",
    datasources = conns["opal"]
  )
})

# Display execution times
time_arm
time_opal

# View summary table (estimates, SE, z-ratio, p-values, sample counts)
mod$coefficients
mod$Nvalid
mod$Nmissing


DSI::datashield.logout(conns)