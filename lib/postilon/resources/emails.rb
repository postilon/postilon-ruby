# frozen_string_literal: true

module Postilon
  module Resources
    class Emails < Base
      # `POST /v1/emails`. `idempotency_key` is sent as the `Idempotency-Key` header: a retry with
      # the same key and body returns the original response instead of sending again. Without
      # `stream`, the email goes in the API key's stream, else `transactional`.
      def send(params = {}, idempotency_key: nil, **fields)
        request("POST", "/v1/emails", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # `POST /v1/emails/batch`: up to 1,000 emails. Either a list of whole emails, each with its own `from`,
      # `to`, content and `scheduled_at` (as Resend's batch send, without `attachments`), or shared content
      # with a `batch` of recipients. One email that cannot be sent refuses the whole batch; with
      # `batch_validation` `permissive` it is left out and listed in the response's `errors` instead.
      # `idempotency_key` is sent as the `Idempotency-Key` header and covers the whole batch.
      def send_batch(params = {}, idempotency_key: nil, batch_validation: nil, **fields)
        request("POST", "/v1/emails/batch", body: params.is_a?(Array) ? params : merge(params, fields), idempotency_key: idempotency_key, batch_validation: batch_validation)
      end

      # `GET /v1/emails/{id}`, with its events.
      def get(email_id)
        request("GET", "/v1/emails/#{id(email_id)}")
      end

      # `GET /v1/emails`, newest first. Takes `limit`, `offset`, `status`, `q` (searches the subject,
      # ID, sender and recipients), `source` (`api` or `smtp`), `stream`, `api_key_id` (emails sent
      # with this API key), `days`, or `from` and `to` (`YYYY-MM-DD`, in the time zone `tz`), `tag`
      # (`name:value`, or a name) and `template_id`.
      def list(params = {}, **fields)
        request("GET", "/v1/emails", query: merge(params, fields))
      end

      # `GET /v1/emails/events`: the events of all emails, oldest first, for copying them into a
      # warehouse. Takes `after` (the last answer's `next_cursor`), `type` (such as
      # `email.delivered,email.bounced`), `since` (RFC 3339) and `limit` (100, at most 1,000). An event
      # is listed about a minute after it was recorded.
      def list_events(params = {}, **fields)
        request("GET", "/v1/emails/events", query: merge(params, fields))
      end

      # `PATCH /v1/emails/{id}`: moves a scheduled email to a new `scheduled_at` in the future
      # (`400 invalid_scheduled_at` otherwise), and adds an `email.rescheduled` event. Fails with
      # `409 cannot_reschedule` once it is no longer `scheduled`.
      def update(email_id, params = {}, **fields)
        request("PATCH", "/v1/emails/#{id(email_id)}", body: merge(params, fields))
      end

      # `POST /v1/emails/{id}/cancel`: a queued or scheduled email; fails with `409 cannot_cancel`
      # once delivery started.
      def cancel(email_id)
        request("POST", "/v1/emails/#{id(email_id)}/cancel")
      end

      # `POST /v1/emails/{id}/resend`: sends an email again, as a new email with the same content, to the same
      # people or to those in `to`. For email sent through the API or SMTP whose content is still stored; fails
      # with `409 cannot_resend` while it waits to be sent. `idempotency_key` is sent as the `Idempotency-Key`
      # header.
      def resend(email_id, params = {}, idempotency_key: nil, **fields)
        request("POST", "/v1/emails/#{id(email_id)}/resend", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # `POST /v1/emails/check`: looks for problems in an email without sending it, and opens its links.
      # Takes `from`, `subject`, `html` and `text`. At most 20 a minute.
      def check(params = {}, **fields)
        request("POST", "/v1/emails/check", body: merge(params, fields))
      end

      # `POST /v1/emails/validate`: whether mail to an address is likely to arrive, without sending any:
      # `result` is `deliverable`, `risky` or `undeliverable`, with a `reason`. 40 credits per address,
      # for workspaces with a paid plan; at most 10 a second.
      def validate(email)
        request("POST", "/v1/emails/validate", body: { email: email })
      end

      # `POST /v1/emails/validate/batch`: `validate` for 1 to 100 addresses at once, about 10 a second:
      # `data` in the order of the request, and `credits_used`. Credits for all are needed at the start;
      # an address listed twice costs once, and one without an answer (`unknown`) nothing.
      def validate_batch(emails)
        request("POST", "/v1/emails/validate/batch", body: { emails: emails })
      end

      # `POST /v1/emails/{id}/share`: a link (`url`) that shows the email to anyone who has it, until
      # `expires_at`, 48 hours later. It cannot be taken back, so do not share an email with a password
      # reset link or a code in it.
      def share(email_id)
        request("POST", "/v1/emails/#{id(email_id)}/share")
      end

      # `GET /v1/emails/export.csv`: the workspace's emails as CSV text, newest first; all of them, or
      # those the filters of `list` match (without `limit` and `offset`).
      def export_csv(params = {}, **fields)
        request("GET", "/v1/emails/export.csv", query: merge(params, fields), raw: true).force_encoding(Encoding::UTF_8)
      end
    end
  end
end
