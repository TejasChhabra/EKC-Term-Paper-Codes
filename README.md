# EKC-Term-Paper-Codes

## Description

This repository contains the R and Stata code for a term paper that tests the Environmental Kuznets Curve (EKC) hypothesis, the idea that pollution first rises and then falls as income per capita grows (an inverted U). It looks at a panel of developed and developing Asian economies – Bangladesh, China, India, Indonesia, Nepal, Thailand, Malaysia, South Korea, Taiwan, UAE, Singapore, Japan and the Philippines – over 1951–2017.

Two pollutants are studied: carbon dioxide (CO2) and sulphur dioxide (SO2). The code first runs the static quadratic regressions of the original EKC paper (Holtz-Eakin and Selden, 1995) and then dynamic regressions with a lagged dependent variable to test the revised EKC hypothesis suggested by later literature (Dasgupta et al., 2002). For each model it reports the income turning point, -b1 / (2 × b2).

## Data

The code needs one merged CSV file, `finalgdpemissionsdata.csv`, built from the three sources below. The data files are not included in this repository and must be downloaded from the sources.

| Source | Data used | Columns the code expects |
|---|---|---|
| Carbon Dioxide Information Analysis Center (CDIAC), Oak Ridge National Laboratory – national fossil-fuel CO2 emissions | Total CO2 emissions from fossil fuels and cement production, and emissions from gas flaring (thousand metric tons of carbon) | `Total.CO2.emissions.from.fossil.fuels.and.cement.production..thousand.metric.tons.of.C.`, `Emissions.from.gas.flaring` |
| Penn World Table (PWT) version 10.01 | `rgdpe` (expenditure-side real GDP at chained PPPs, millions of 2017 USD) and `pop` (population, millions) | `rgdpe`, `pop` |
| NASA Socioeconomic Data and Applications Center (SEDAC) – Global Anthropogenic Sulfur Dioxide Emissions, 1850–2005: National and Regional Data Set by Source Category, version 2.86 | Total anthropogenic SO2 emissions | `total_SO2` |

The merged file also needs a country name column `Nation` (in capitals, e.g. `INDIA`) and a `year` column.

Notes on the variables:

- **CO2**: emissions are taken net of gas flaring. CDIAC reports tonnes of carbon, so the code multiplies by 3.664 to convert carbon to CO2.
- **GDP**: Holtz-Eakin and Selden used the PWT 5.0 "RGDPCH" series in 1986 USD, which is no longer available. The "RGDPE" series is used instead, as expenditure-based GDP is a better measure for comparing living standards. It is converted from 2017 USD to 1986 USD with a US CPI ratio of 0.447 (109.6 / 245.1).
- **SO2**: the SEDAC data ends in 2005, so the SO2 regressions cover a shorter period than the CO2 regressions.

## Files

- `EKC Quadratic Regressions.R` – reads the merged data, creates per capita CO2, SO2 and GDP, keeps the chosen countries and years, draws scatter and smoothed plots, runs the quadratic two-way fixed effects regressions (clustered by country) and prints the turning points. It saves the subsetted data as `subsetdata.csv` and the regression tables as `regressionsekcfinal.html`, `table1.html` and `table2.html`.
- `EKC Quadratic Time Lag Regressions.do` – reads `subsetdata.csv` and runs the dynamic (time lag) fixed effects regressions with year effects and standard errors clustered by country, then computes the turning points with `nlcom`.

## How to run

1. Put `finalgdpemissionsdata.csv` in one folder.
2. Change the folder paths in the two lines below to that folder:

   | File | Line | Change this |
   |---|---|---|
   | `EKC Quadratic Regressions.R` | 12 | `setwd("C:/path/to/your/EKC/folder")` |
   | `EKC Quadratic Time Lag Regressions.do` | 3 | `cd "C:/path/to/your/EKC/folder"` |

   If your merged file has a different name, also change line 13 of the R code: `read.csv("finalgdpemissionsdata.csv")`.
3. Run the R code first. Check that the country check prints `character(0)`. If it prints a country, that name is spelt differently in your data, so edit the `countries` list.
4. Run the Stata do-file. It reads `subsetdata.csv`, which the R code saved in the same folder.

R packages needed: `ggplot2`, `dplyr`, `lmtest`, `olsrr`, `sandwich`, `margins`, `plm`, `stargazer`, `lfe`.

## References

- Holtz-Eakin, D. and Selden, T. M. (1995). Stoking the fires? CO2 emissions and economic growth. *Journal of Public Economics*, 57(1), 85–101.
- Dasgupta, S., Laplante, B., Wang, H. and Wheeler, D. (2002). Confronting the Environmental Kuznets Curve. *Journal of Economic Perspectives*, 16(1), 147–168.
