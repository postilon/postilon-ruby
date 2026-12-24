# frozen_string_literal: true

module Postilon
  module Resources
    # Mailboxes on an inbound domain, with threads to read, label and answer
    # (https://postilon.com/docs/inboxes). `inbox_id` is the inbox's ID (`ibx_…`) or its address.
    class Inboxes < Base
      # `email_address` (on an inbound domain), with optional `name` and `from_name`.
      def create(params = {}, **fields)
        request("POST", "/v1/inboxes", body: merge(params, fields))
      end

      # Every inbox, newest first, in one list.
      def list
        request("GET", "/v1/inboxes")
      end

      def get(inbox_id)
        request("GET", "/v1/inboxes/#{id(inbox_id)}")
      end

      # Changes `name` or `from_name` (`''` removes it).
      def update(inbox_id, params = {}, **fields)
        request("PATCH", "/v1/inboxes/#{id(inbox_id)}", body: merge(params, fields))
      end

      # Deletes the inbox with its threads and labels.
      def delete(inbox_id)
        request("DELETE", "/v1/inboxes/#{id(inbox_id)}")
      end

      # `POST /v1/inboxes/{inbox_id}/emails`: sends a new email from the inbox, starting a thread:
      # `to`, `cc`, `bcc`, `subject`, `html` or `text`, `attachments`. Needs a live key.
      # `idempotency_key` is sent as the `Idempotency-Key` header.
      def send(inbox_id, params = {}, idempotency_key: nil, **fields)
        request("POST", "/v1/inboxes/#{id(inbox_id)}/emails", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # Threads, most recently active first. Takes `folders` (comma-separated, default `inbox`),
      # `labels` (comma-separated label IDs), `read` (`true` or `false`), `assignee` (a member's email
      # address, or `none`), `q`, `limit` and `offset`.
      def list_threads(inbox_id, params = {}, **fields)
        request("GET", "/v1/inboxes/#{id(inbox_id)}/threads", query: merge(params, fields))
      end

      # Like `list_threads`, with the search in `query`: it matches the subject, the addresses and the
      # text of the messages.
      def search_threads(inbox_id, params = {}, **fields)
        request("GET", "/v1/inboxes/#{id(inbox_id)}/threads/search", query: merge(params, fields))
      end

      def get_thread(inbox_id, thread_id)
        request("GET", thread_path(inbox_id, thread_id))
      end

      # Marks it read or unread with `read`, moves it with `folder` (`inbox`, `archive`, `spam` or
      # `trash`), or assigns it with `assignee_email` (an active member's; `nil` for nobody).
      def update_thread(inbox_id, thread_id, params = {}, **fields)
        request("PATCH", thread_path(inbox_id, thread_id), body: merge(params, fields))
      end

      # Moves the thread to the trash.
      def delete_thread(inbox_id, thread_id)
        request("DELETE", thread_path(inbox_id, thread_id))
      end

      # The thread's messages, oldest first, with their content.
      def list_thread_emails(inbox_id, thread_id)
        request("GET", "#{thread_path(inbox_id, thread_id)}/emails")
      end

      def get_thread_email(inbox_id, thread_id, email_id)
        request("GET", "#{thread_path(inbox_id, thread_id)}/emails/#{id(email_id)}")
      end

      # Replies to a message of the thread: `html` or `text`, and optionally `subject`, `cc`, `bcc`,
      # `reply_all` and `attachments`. Needs a live key. `idempotency_key` is sent as the
      # `Idempotency-Key` header.
      def reply(inbox_id, thread_id, email_id, params = {}, idempotency_key: nil, **fields)
        request("POST", "#{thread_path(inbox_id, thread_id)}/emails/#{id(email_id)}/reply", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # Sends a message of the thread on, with its attachments: `to`, and optionally `cc`, `bcc`,
      # `subject`, a note in `html` or `text`, and more `attachments`. Needs a live key.
      # `idempotency_key` is sent as the `Idempotency-Key` header.
      def forward(inbox_id, thread_id, email_id, params = {}, idempotency_key: nil, **fields)
        request("POST", "#{thread_path(inbox_id, thread_id)}/emails/#{id(email_id)}/forward", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # Saves an email to send later: `to`, `cc`, `bcc`, `subject`, `html` or `text`. With `thread_id`
      # and `reply_to_email_id` it answers that message, `reply_all` too; a message has one draft at a
      # time, so asking for a second returns the first.
      def create_draft(inbox_id, params = {}, **fields)
        request("POST", "/v1/inboxes/#{id(inbox_id)}/drafts", body: merge(params, fields))
      end

      # Drafts, last changed first. Takes `thread_id`, `limit` and `offset`.
      def list_drafts(inbox_id, params = {}, **fields)
        request("GET", "/v1/inboxes/#{id(inbox_id)}/drafts", query: merge(params, fields))
      end

      def get_draft(inbox_id, draft_id)
        request("GET", draft_path(inbox_id, draft_id))
      end

      # Changes the fields given; `html` or `text` replaces both.
      def update_draft(inbox_id, draft_id, params = {}, **fields)
        request("PATCH", draft_path(inbox_id, draft_id), body: merge(params, fields))
      end

      # Discards the draft.
      def delete_draft(inbox_id, draft_id)
        request("DELETE", draft_path(inbox_id, draft_id))
      end

      # Sends the draft, which is then gone. Needs a live key. A draft is sent once: sending it again
      # returns the same email. With `expected_updated_at:`, its `updated_at` as you last read it, a draft that
      # was changed after that is not sent (`409 draft_changed`).
      def send_draft(inbox_id, draft_id, expected_updated_at: nil)
        body = expected_updated_at && { expected_updated_at: expected_updated_at }
        request("POST", "#{draft_path(inbox_id, draft_id)}/send", body: body)
      end

      # Attaches a file, up to 20 to a draft, and returns the draft: `filename: "a.pdf", content:
      # Base64.strict_encode64(bytes)`, with a `content_type:` or, for an inline image, a `content_id:`.
      def add_draft_attachment(inbox_id, draft_id, params = {}, **fields)
        request("POST", "#{draft_path(inbox_id, draft_id)}/attachments", body: merge(params, fields))
      end

      # Removes a file from the draft and returns the draft.
      def delete_draft_attachment(inbox_id, draft_id, attachment_id)
        request("DELETE", "#{draft_path(inbox_id, draft_id)}/attachments/#{id(attachment_id)}")
      end

      # Adds labels to the thread: `labels: ["lbl_…"]`.
      def add_thread_labels(inbox_id, thread_id, params = {}, **fields)
        request("POST", "#{thread_path(inbox_id, thread_id)}/labels", body: merge(params, fields))
      end

      # Replaces the thread's labels: `labels: ["lbl_…"]` (`[]` clears them).
      def set_thread_labels(inbox_id, thread_id, params = {}, **fields)
        request("PUT", "#{thread_path(inbox_id, thread_id)}/labels", body: merge(params, fields))
      end

      def remove_thread_label(inbox_id, thread_id, label_id)
        request("DELETE", "#{thread_path(inbox_id, thread_id)}/labels/#{id(label_id)}")
      end

      # The inbox's labels, oldest first, in one list.
      def list_labels(inbox_id)
        request("GET", "/v1/inboxes/#{id(inbox_id)}/labels")
      end

      # `name`, and `color` as `#RRGGBB` (picked for you when left out).
      def create_label(inbox_id, params = {}, **fields)
        request("POST", "/v1/inboxes/#{id(inbox_id)}/labels", body: merge(params, fields))
      end

      def update_label(inbox_id, label_id, params = {}, **fields)
        request("PATCH", "/v1/inboxes/#{id(inbox_id)}/labels/#{id(label_id)}", body: merge(params, fields))
      end

      # Deletes the label; it leaves every thread.
      def delete_label(inbox_id, label_id)
        request("DELETE", "/v1/inboxes/#{id(inbox_id)}/labels/#{id(label_id)}")
      end

      private

      def draft_path(inbox_id, draft_id)
        "/v1/inboxes/#{id(inbox_id)}/drafts/#{id(draft_id)}"
      end

      def thread_path(inbox_id, thread_id)
        "/v1/inboxes/#{id(inbox_id)}/threads/#{id(thread_id)}"
      end
    end
  end
end
