# OpenPrescribing in R <a href="https://bennettoxford.github.io/opr/"><img src="man/figures/logo.png" align="right" height="139" alt="opr website" /></a>

<!-- badges: start -->
[![R-CMD-check](https://github.com/bennettoxford/opr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/bennettoxford/opr/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

## Overview

The `opr` package helps researchers access and analyse the [OpenPrescribing.net](https://openprescribing.net/) BigQuery database in R, with [`dplyr`](https://dplyr.tidyverse.org/) instead of SQL.
The prescribing data comes from the monthly [English prescribing data (EPD)](https://www.nhsbsa.nhs.uk/prescription-data/prescribing-data/english-prescribing-data-epd) published by the NHS Business Services Authority.
Want to work with the data? See the [Get started](https://bennettoxford.github.io/opr/articles/opr.html) guide.

## Installation

Install the development version from GitHub:

```r
# install.packages("pak")
pak::pak("bennettoxford/opr")
```

On Windows, you may also need the version of [Rtools](https://cran.r-project.org/bin/windows/Rtools/) that matches your version of R.

## Usage

You need BigQuery credentials, see [Connect to BigQuery](https://bennettoxford.github.io/opr/articles/connect-bigquery.html).

```r
library(opr)
library(dplyr)

con <- connect_bq()

# Prescribing of metformin 500mg MR tablets in early 2023
get_normalised_prescribing(
  con,
  bnf_codes = "0601022B0AAASAS",
  start_date = "2023-01-01",
  end_date = "2023-03-01"
) |>
  collect()
```

Nothing is downloaded until you call `collect()`.

## For developers

See [DEVELOPERS.md](DEVELOPERS.md).

## Licence

### R package

The `opr` package is licensed under the [MIT License](LICENSE.md).

### Prescribing data

The prescribing data is published by the NHS Business Services Authority and licensed under the [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
Contains public sector information licensed under the Open Government Licence v3.0.
