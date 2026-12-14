##########################################################################################
# DIRECTORIES
##########################################################################################
# R CMD check golemcrypto
# R CMD Rd2pdf golemcrypto
# R CMD build golemcrypto --resave-data
# .rs.restartR()
library(devtools)
library(roxygen2)
rm(list = ls())
graphics.off()
cat("\014")
##########################################################################################
# FUNCTIONS PACKAGE
##########################################################################################
directory <- dirname(rstudioapi::getActiveDocumentContext()$path)
setwd(directory)
# usethis::create_package("golemcrypto")
document()
test()
if ("golemcrypto" %in% loadedNamespaces()) unloadNamespace("golemcrypto")
if ("golemcrypto" %in% rownames(installed.packages())) remove.packages("golemcrypto")
install()
library(golemcrypto)

pkgdown::build_site(getwd(), lazy = TRUE)
system("R CMD Rd2pdf . --force --no-preview --output=golemcrypto.pdf")
if (.Platform$OS.type == "windows") shell.exec("golemcrypto.pdf") else system("evince golemcrypto.pdf")
system("R CMD build . --resave-data")

readRenviron("~/GitHub/golemcrypto/.Renviron")
Sys.getenv("COINMARKETCAP_APIKEY")
golemcrypto::run_app()
