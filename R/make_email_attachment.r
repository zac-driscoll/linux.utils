#' Create a Microsoft Graph File Attachment
#'
#' Converts a local file into a Microsoft Graph API-compatible attachment object.
#' The file is read and base64-encoded for inclusion in a \code{sendMail} request.
#'
#' @param path Character string. Path to the file to attach.
#'
#' @return A named list representing a Microsoft Graph file attachment object.
#'   This can be passed directly into the \code{attachments} argument of
#'   \code{send_email_graph()}.
#'
#' @details
#' The returned object includes:
#' \itemize{
#'   \item \code{@odata.type = "#microsoft.graph.fileAttachment"}
#'   \item \code{name}: The file name (basename of the path)
#'   \item \code{contentType}: MIME type inferred using \code{mime::guess_type()}
#'   \item \code{contentBytes}: Base64-encoded file contents
#' }
#'
#' Large attachments (>3–4 MB) may fail with this method due to Graph API limits.
#' For larger files, consider using upload sessions instead.
#'
#' @examples
#' \dontrun{
#' att <- make_graph_attachment("report.pdf")
#'
#' send_email_graph(
#'   gr = gr,
#'   from_user = "user@domain.com",
#'   to = "recipient@domain.com",
#'   subject = "Report",
#'   body = "See attached.",
#'   attachments = list(att)
#' )
#' }
#'
#' @export
make_graph_attachment <- function(path) {
  stopifnot(
    is.character(path),
    length(path) == 1,
    file.exists(path)
  )

  mime_type <- mime::guess_type(path)
  if (is.na(mime_type)) {
    mime_type <- "application/octet-stream"
  }

  list(
    "@odata.type" = "#microsoft.graph.fileAttachment",
    name = basename(path),
    contentType = mime_type,
    contentBytes = base64enc::base64encode(path)
  )
}