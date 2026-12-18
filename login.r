library(DSI)
library(DSMolgenisArmadillo)
library(dsBaseClient)
library(MolgenisArmadillo)


url <- "http://localhost:8000"
token <- armadillo.get_credentials(url)
builder <- DSI::newDSLoginBuilder()

builder$append(
  server = "armadillo",
  url = url,
  token = token@access_token,
  driver = "ArmadilloDriver")

logindata <- builder$build()
conns <- DSI::datashield.login(logins = logindata)

datashield.assign.table(
  conns,
  symbol = "countdata",
  table = "rnaseq/data/countdata"
)

# Opal
# The login data object is a data.frame
builder <- DSI::newDSLoginBuilder()
builder$append(server="server1", url="http://localhost:8880",
               user="administrator", password="password")
logindata <- builder$build()

# Then perform login in each server
library(DSOpal)
connections <- datashield.login(logins=logindata)

DSI::datashield.assign.table(
  connections,
  symbol = "countdata",
  table = "rnaseq.countdata"
)

ds.mean(datasources = conns, "countdata$X3_2046_B")
  