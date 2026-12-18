FROM datashield/rock-base:latest

# Install package management tools
RUN R -e "install.packages(c('remotes', 'BiocManager'))"

# Install Bioconductor dependencies
RUN R -e "BiocManager::install('DESeq2', ask=FALSE, Ncpus = parallel::detectCores(), update=FALSE)"

# Install DataSHIELD server-side package
RUN R -e "remotes::install_github('isglobal-brge/dsOmics', dependencies=TRUE)"