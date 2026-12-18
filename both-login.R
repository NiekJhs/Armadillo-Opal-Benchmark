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
  symbol = "countdata",
  table = "rnaseq/data/countdata"
)

# Opal
DSI::datashield.assign.table(
  conns["opal"],
  symbol = "countdata",
  table = "rnaseq.countdata"
)


mean_result <- dsBaseClient::ds.mean(
  x = "countdata$X3_2046_B",
  datasources = conns
)

print(mean_result)

DSI::datashield.logout(conns)
