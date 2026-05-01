create_graph_login_mmsd <- function(
  creds_file = Sys.getenv("MS365R_CREDS_FILE", unset = NA_character_),
  tenant = Sys.getenv("MS365R_TENANT", unset = NA_character_),
  app = Sys.getenv("MS365R_APP_ID", unset = NA_character_),
  secret = Sys.getenv("MS365R_CLIENT_SECRET", unset = NA_character_)
) {

  if (!is.na(creds_file) && nzchar(creds_file)) {
    if (!file.exists(creds_file)) {
      stop("Credentials file not found: ", creds_file)
    }

    readRenviron(creds_file)

    tenant <- Sys.getenv("MS365R_TENANT", unset = NA_character_)
    app    <- Sys.getenv("MS365R_APP_ID", unset = NA_character_)
    secret <- Sys.getenv("MS365R_CLIENT_SECRET", unset = NA_character_)
  }

  vars <- c(
    MS365R_TENANT = tenant,
    MS365R_APP_ID = app,
    MS365R_CLIENT_SECRET = secret
  )

  missing <- names(vars)[is.na(vars) | !nzchar(vars)]

  if (length(missing) > 0) {
    stop(
      "Missing Microsoft Graph credentials:\n  ",
      paste(missing, collapse = "\n  ")
    )
  }

  message("Authenticating to Microsoft Graph (client credentials)...")

  gr <- AzureGraph::create_graph_login(
    tenant    = tenant,
    app       = app,
    password  = secret,
    auth_type = "client_credentials"
  )

  invisible(gr)
}