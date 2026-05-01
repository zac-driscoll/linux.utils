#' Send an Email with Microsoft Graph
#'
#' Sends an email through the Microsoft Graph `sendMail` endpoint using an
#' authenticated Graph client.
#'
#' @param gr An authenticated Microsoft Graph client, such as one returned by
#'   [create_graph_login_mmsd()].
#' @param from_user Character string. Email address or user ID of the mailbox
#'   sending the message.
#' @param to Character vector. One or more recipient email addresses.
#' @param subject Character string. Email subject line.
#' @param body Character string. Email body content.
#' @param body_type Character string. Either `"Text"` or `"HTML"`. Defaults to
#'   `"Text"`.
#' @param attachments Optional list of Microsoft Graph file attachment objects,
#'   such as those created by [make_graph_attachment()].
#' @param save_to_sent_items Logical. Whether to save the sent message to the
#'   sender's Sent Items folder. Defaults to `TRUE`.
#'
#' @return The Microsoft Graph API response, returned invisibly.
#'
#' @details
#' This function builds the request body expected by the Microsoft Graph
#' `users/{id}/sendMail` endpoint. The `body` argument is the email body content;
#' internally, the full request payload is passed to `call_graph_endpoint()`.
#'
#' @examples
#' \dontrun{
#' gr <- create_graph_login_mmsd()
#' att <- make_graph_attachment("report.pdf")
#'
#' send_email_graph(
#'   gr = gr,
#'   from_user = "user@domain.com",
#'   to = c("recipient@domain.com"),
#'   subject = "Report",
#'   body = "See attached.",
#'   attachments = list(att)
#' )
#' }
#'
#' @export
send_email_graph <- function(gr,
                             from_user,
                             to,
                             subject,
                             body,
                             body_type = c("Text", "HTML"),
                             attachments = NULL,
                             save_to_sent_items = TRUE) {
  body_type <- match.arg(body_type)

  stopifnot(
    is.character(from_user),
    length(from_user) == 1,
    is.character(to),
    length(to) >= 1,
    is.character(subject),
    length(subject) == 1,
    is.character(body),
    length(body) == 1
  )

  message <- list(
    subject = subject,
    body = list(
      contentType = body_type,
      content = body
    ),
    toRecipients = lapply(to, function(address) {
      list(
        emailAddress = list(address = address)
      )
    })
  )

  if (!is.null(attachments)) {
    message$attachments <- attachments
  }

  email_payload <- list(
    message = message,
    saveToSentItems = save_to_sent_items
  )

  response <- gr$call_graph_endpoint(
    op = sprintf("users/%s/sendMail", from_user),
    body = email_payload,
    http_verb = "POST"
  )

  invisible(response)
}