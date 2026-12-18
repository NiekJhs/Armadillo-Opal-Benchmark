# Libraries
library(DSI)
library(DSOpal)
library(DSMolgenisArmadillo)
library(MolgenisArmadillo)
library(dsBaseClient)
library(DESeq2)
library(dsOmicsClient)
library(org.Hs.eg.db)
library(cluster)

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
datashield.assign.table(
  conns["armadillo"],
  symbol = "countdata",
  table = "rnaseq/data/countdata"
)

datashield.assign.table(
  conns["armadillo"],
  symbol = "meta",
  table = "rnaseq/data/metadata"
)

mean_result <- dsBaseClient::ds.mean(
  x = "countdata$X3_2046_B",
  datasources = conns
)

unconverted <- read_csv("~/Documents/BI-datasets/countdata.csv")

unconverted$geneName
gene_df <- bitr(
  names(unconverted),
  fromType = "ENSEMBL",
  toType   = "ENTREZID",
  OrgDb    = org.Hs.eg.db
)

dsOmicsClient::ds.createRSE(
  rnaseq = "countdata",
  phe = "meta",
  annotCols = NULL,
  newobj.name = "RSE",
  datasources = conns["armadillo"]
)

results <- ds.DESeq2(
  model = ~ condition,
  set = "RSE",
  test = "Wald",
  fitType = "parametric",
  sfType = "ratio",
  contrast = c("voor.na", "voor", "na"),
  datasources = armadillo
)

print(results)
