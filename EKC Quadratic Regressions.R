rm(list=ls())
library(ggplot2)
library(dplyr)
library(lmtest)
library(olsrr)
library(sandwich)
library(margins)
library(plm) #optional
library(stargazer)
library(lfe)
# CHANGE THIS: the folder that holds the merged data set (all outputs are also saved here)
setwd("C:/path/to/your/EKC/folder")
finalgdpemissionsdata<-read.csv("finalgdpemissionsdata.csv")

# finding per capita values for CO2,SO2 and GDP. Using 0.447 (US CPI 1986 / US CPI 2017 = 109.6 / 245.1) to convert 2017 USD to 1986 USD and make results comparable to Holtz-Eakin's Results
# CDIAC reports thousand metric tons of carbon, so multiplying by 3.664 converts carbon to CO2
finalgdpemissionsdata$co2<-(as.numeric(finalgdpemissionsdata$Total.CO2.emissions.from.fossil.fuels.and.cement.production..thousand.metric.tons.of.C.)-as.numeric(finalgdpemissionsdata$Emissions.from.gas.flaring))*3.664
finalgdpemissionsdata$co2pc<-as.numeric(finalgdpemissionsdata$co2)/as.numeric(finalgdpemissionsdata$pop)
finalgdpemissionsdata$gdppc<-as.numeric(finalgdpemissionsdata$rgdpe)*0.447/as.numeric(finalgdpemissionsdata$pop)
finalgdpemissionsdata$so2pc<-as.numeric(finalgdpemissionsdata$total_SO2)/as.numeric(finalgdpemissionsdata$pop)

# subsetting over years 
subset1 <- subset(finalgdpemissionsdata,year > 1950 & year < 2018)

# subsetting 2 - subsetting over chosen countries 
countries <- c("BANGLADESH", "INDIA", "THAILAND", "MALAYSIA", "INDONESIA",
               "NEPAL", "PHILIPPINES", "CHINA", "SOUTH KOREA",
               "UNITED ARAB EMIRATES", "TAIWAN", "SINGAPORE", "JAPAN")
subset2 <- subset1 %>%
  filter(Nation %in% countries)

# checking that every chosen country was found (should print character(0))
# if a country is printed here, its name is spelt differently in the data set (e.g. "CHINA (MAINLAND)")
print(setdiff(countries, unique(subset2$Nation)))

# saving the subsetted data set so that the Stata do-file can use it
write.csv(subset2, "subsetdata.csv", row.names = FALSE, na = "")


#scatter plot for all countries chosen over CO2
ggplot(data=subset2)+geom_point(aes(x=gdppc, y=co2pc))+ xlab("GDP per capita")+
  ylab("CO2 emissions Per Capita")+ggtitle("Scatter Plot of GDP and CO2")

# Creating a line of best fit to test the inverted U shape for CO2 per capita
ggplot(data=subset2)+geom_smooth(aes(x=gdppc,y=co2pc))+xlab("GDP Per Capita")+
  ylab("CO2 Emissions Per Capita")+ggtitle("Smooth Line of CO2 and GDP")

#scatter plot for all countries chosen over SO2
ggplot(data=subset2)+geom_point(aes(x=gdppc, y=so2pc))+ xlab("GDP per capita")+
  ylab("SO2 emissions Per Cpaita")+ggtitle("Scatter Plot of GDP and SO2")

# Creating a line of best fit to test the inverted U shape for SO2 per capita
ggplot(data=subset2)+geom_smooth(aes(x=gdppc,y=so2pc))+xlab("GDP Per Capita")+
  ylab("SO2 Emissions Per Capita")+ggtitle("Smooth Line of SO2 and GDP")

# Running quadratic regressions and finding the relevant turning points for CO2 and SO2

model1 <- felm(co2pc~gdppc+I(gdppc^2)|Nation + year |0|Nation,subset2)
turningpoint1 <- -model1$coefficients[1]/(2*model1$coefficients[2])
print(turningpoint1)
stargazer(model1, type="text")

model2 <- felm(so2pc~gdppc+I(gdppc^2)|Nation + year |0|Nation,subset2)
turningpoint2 <- -model2$coefficients[1]/(2*model2$coefficients[2])
print(turningpoint2)
stargazer(model2, type="text")

#Showcasing Results together and publishing them together and separetly 
stargazer(model1,model2, type="text")
stargazer(model1,model2, type="html", out = "regressionsekcfinal.html")
stargazer(model1,type="html", out = "table1.html")
stargazer(model2,type="html", out = "table2.html")
