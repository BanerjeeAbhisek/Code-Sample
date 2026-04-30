## This code is used for constructing the data200 dataset which is used for Broad economic
## period.
## RealGDP.xls is takne from the FRED database
## PothentialGDP.xls is takne from the FRED database
## PCEDeflator.xls is takne from the FRED database
## WuXiaShadowRate.xlsx is taken from the website of Federal reserve bank of Atlanta



# Load the packages
library(dplyr)
library(lubridate)
library(readxl)
# Read the datas:
RealGDP <- read_excel("RealGDP.xls")
PotentialGDP <- read_excel("PothentialGDP.xls")
PCEDeflator <- read_excel("PCEDeflator.xls")
ShadowRate <- read_excel("WuXiaShadowRate.xlsx")


#  Construct the dataframe data200
PotentialGDP = PotentialGDP$...2[-c(1:10)]
RealGDP = RealGDP$...2[-c(1:10)]
PCEDeflator = PCEDeflator$...2[-c(1:10)]
PotentialGDP <- PotentialGDP[-c((length(PotentialGDP)-4):length(PotentialGDP))]
RealGDP <- RealGDP[-c((length(RealGDP)-4):length(RealGDP))]
PCEDeflator <- PCEDeflator[-c((length(PCEDeflator)-4):length(PCEDeflator))]

shadow_df = data.frame(date= ShadowRate$...1, FedFunds= ShadowRate$`Effective federal funds rate (% p.a.), last business day of month`, shadows= ShadowRate$`Wu-Xia shadow federal funds rate (last business day of month)`)
shadow_df$modified_shadow <- ifelse(is.na(shadow_df$shadows), shadow_df$FedFunds, shadow_df$shadows)


shadow_df$date <- as.Date(shadow_df$date, format = "%Y-%m-%d")  # Adjust the format as per your date format
shadow_df_quarterly <- shadow_df %>%
  mutate(quarter = floor_date(date, "quarter")) %>%
  group_by(quarter) %>%
  summarise(
    Avg_FedFunds = mean(FedFunds, na.rm = TRUE),
    Avg_shadows = mean(shadows, na.rm = TRUE),
    Avg_modified_shadow = mean(modified_shadow, na.rm = TRUE)
  )
shadowRatesUse = shadow_df_quarterly$Avg_modified_shadow[-length(shadow_df_quarterly$Avg_modified_shadow)]
data200=data.frame(RealGDP,PotentialGDP,PCEDeflator,shadowRatesUse) #1960 Q1 to 2021 Q3
data200[] <- lapply(data200, as.numeric)


# Export the dataset to a text file
write.table(data200, "data200.txt", sep = " ", row.names = FALSE, col.names = TRUE)



#################### Make the plotting data for shadow and fed funds ######################

shadow_df_quarterly <- shadow_df %>%
  mutate(quarter = floor_date(date, "quarter")) %>%
  group_by(quarter) %>%
  summarise(
    Avg_FedFunds = mean(FedFunds, na.rm = TRUE),
    Avg_shadows = mean(shadows, na.rm = TRUE)
  )

shadowRatesPlot = shadow_df_quarterly$Avg_shadows[-length(shadow_df_quarterly$Avg_shadows)]
shadowRatesPlot = na.omit(shadowRatesPlot )
shadowRatesPlot  = array(shadowRatesPlot )
ffrPlot = shadow_df_quarterly$Avg_FedFunds[-length(shadow_df_quarterly$Avg_FedFunds)]
write.table(shadowRatesPlot, "shadowRatesPlot.txt", sep = " ", row.names = FALSE, col.names = TRUE)
write.table(ffrPlot, "ffrPlot.txt", sep = " ", row.names = FALSE, col.names = TRUE)


