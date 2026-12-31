# Connect to BigQuery

This guide shows how to get access to the OpenPrescribing BigQuery
database and connect to it from R.

## Get access

Tag `@bigquery_admins` in any public Slack channel. An admin will send
you a JSON file with your credentials in a private message. It looks
something like this:

``` json
{
  "type": "ACCOUNT_TYPE",
  "project_id": "PROJECT_ID",
  "private_key_id": "PRIVATE_KEY_ID",
  "private_key": "PRIVATE_KEY",
  "client_email": "CLIENT_EMAIL",
  "client_id": "CLIENT_ID",
  "auth_uri": "AUTH_URI",
  "token_uri": "TOKEN_URI",
  "auth_provider_x509_cert_url": "AUTH_CERTIFICATE",
  "client_x509_cert_url": "CLIENT_CERTIFICATE",
  "universe_domain": "DOMAIN"
}
```

**Never commit this file to GitHub or share it with anyone.**

## Store your credentials

Store the file anywhere on your computer. A hidden folder in your home
directory works well:

**On macOS/Linux:**

``` bash
~/.config/openprescribing/bq-credentials.json
```

**On Windows:**

``` bash
C:/Users/YOUR_USERNAME/.config/openprescribing/bq-credentials.json
```

## Set up the environment variable

[`connect_bq()`](https://bennettoxford.github.io/opr/reference/connect_bq.md)
finds your credentials with the `OP_CREDENTIALS` environment variable.
Open your `.Renviron` file to set it:

``` r

# Open your .Renviron file
usethis::edit_r_environ()
```

Add the path to your credentials file:

``` bash
# macOS/Linux
OP_CREDENTIALS=~/.config/openprescribing/bq-credentials.json

# Windows
OP_CREDENTIALS=C:/Users/YOUR_USERNAME/.config/openprescribing/bq-credentials.json
```

**Restart R for the change to take effect.**

## Connect from R

[`connect_bq()`](https://bennettoxford.github.io/opr/reference/connect_bq.md)
connects to the `hscic` dataset in the `ebmdatalab` project. You might
need to log in with your Google account the first time.

``` r

library(opr)

con <- connect_bq()
```

Use the arguments to change the dataset or the environment variable:

``` r

con <- connect_bq(dataset = "dmd", credentials_var = "MY_OTHER_CREDENTIALS")
```

The connection works with `DBI`, `dplyr`, and `dbplyr`:

``` r

# List all available tables
DBI::dbListTables(con)

# Create a lazy query against any table
dplyr::tbl(con, "practices")
```

If something is not set up correctly,
[`connect_bq()`](https://bennettoxford.github.io/opr/reference/connect_bq.md)
tells you what to fix:

``` r

opr::connect_bq(credentials_var = "VARIABLE_THAT_IS_NOT_SET")
#> Error in `opr::connect_bq()`:
#> ! Environment variable `VARIABLE_THAT_IS_NOT_SET` is not set.
#> ℹ Set it in your '.Renviron' file to point to your BigQuery credentials JSON
#>   file.
#> ℹ You can edit your '.Renviron' file using `usethis::edit_r_environ()`.
#> ℹ See `vignette("connect-bigquery", package = "opr")` for detailed setup
#>   instructions.
```

## Next steps

[Get started](https://bennettoxford.github.io/opr/articles/opr.md) with
the data, or look at the [Database
schema](https://bennettoxford.github.io/opr/articles/database-schema.md)
to see what’s available and how the data is structured.
