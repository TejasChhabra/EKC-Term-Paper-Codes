** Using the subsetted data set from the R code (subsetdata.csv, saved by EKC Quadratic Regressions.R)
clear
cd "C:/path/to/your/EKC/folder" // CHANGE THIS: the same folder used in the R code
import delimited "subsetdata.csv", case(preserve) clear

encode Nation, gen(id) //this generates numeric values for your nation variable (it is string)
xtset id year // this sets panel as id and year

// making sure the variables are numeric (any leftover "NA" text is treated as missing)
destring co2pc gdppc so2pc, replace ignore("NA")

** Running a Time Lag quadratic regression for co2pc with year fixed effects and clustering of the standard error at the panel level.
xtreg co2pc gdppc c.gdppc#c.gdppc l.co2pc i.year, fe cl(id)
** Finding the turning point: -b1/(2*b2)
nlcom -_b[gdppc]/(2*_b[c.gdppc#c.gdppc])

** Running the same regression for so2pc
xtreg so2pc gdppc c.gdppc#c.gdppc l.so2pc i.year, fe cl(id) // the time dynamic regression
** Finding the turning point: -b1/(2*b2)
nlcom -_b[gdppc]/(2*_b[c.gdppc#c.gdppc])
