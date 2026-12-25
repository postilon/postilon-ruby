# frozen_string_literal: true

module Postilon
  module Resources
    # Marketing email to a segment of contacts (https://postilon.com/docs/broadcasts).
    class Broadcasts < Base
      # Creates a draft: `name`, `from`, `reply_to`, `subject`, `preview_text`, `segment_id`,
      # `topic_id`, `html` and `text`. With `send` set to `true` it is sent, or scheduled at
      # `scheduled_at`, too.
      def create(params = {}, **fields)
        request("POST", "/v1/broadcasts", body: merge(params, fields))
      end

      # Newest first, without content.
      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/broadcasts", query: merge(params, fields))
      end

      # With `stats` once sent.
      def get(broadcast_id)
        request("GET", "/v1/broadcasts/#{id(broadcast_id)}")
      end

      # Changes a draft or scheduled broadcast.
      def update(broadcast_id, params = {}, **fields)
        request("PATCH", "/v1/broadcasts/#{id(broadcast_id)}", body: merge(params, fields))
      end

      # Deletes a draft, scheduled or canceled broadcast.
      def delete(broadcast_id)
        request("DELETE", "/v1/broadcasts/#{id(broadcast_id)}")
      end

      # Sends now, or with `scheduled_at` (RFC 3339, up to 30 days ahead) at that time.
      def send(broadcast_id, params = {}, **fields)
        request("POST", "/v1/broadcasts/#{id(broadcast_id)}/send", body: merge(params, fields, empty: nil))
      end

      # Stops a scheduled broadcast, or the queued emails of a sent one.
      def cancel(broadcast_id)
        request("POST", "/v1/broadcasts/#{id(broadcast_id)}/cancel")
      end

      # Ends an A/B test early: the version, "a", "b", "c" or "d", goes to the rest of the segment now.
      def choose_winner(broadcast_id, winner)
        request("POST", "/v1/broadcasts/#{id(broadcast_id)}/winner", body: { winner: winner })
      end

      # Copies the broadcast into a new draft.
      def duplicate(broadcast_id)
        request("POST", "/v1/broadcasts/#{id(broadcast_id)}/duplicate")
      end

      # Sends a test to up to 5 addresses: `to: ["you@acme.com"]`.
      def test(broadcast_id, params = {}, **fields)
        request("POST", "/v1/broadcasts/#{id(broadcast_id)}/test", body: merge(params, fields))
      end

      # The broadcast's emails and their status.
      # Takes `status`, `limit` and `offset`.
      def list_recipients(broadcast_id, params = {}, **fields)
        request("GET", "/v1/broadcasts/#{id(broadcast_id)}/recipients", query: merge(params, fields))
      end

      # `GET /v1/broadcasts/{id}/recipients/export.csv`: every email of the broadcast as CSV text, with when it
      # was delivered, first opened and first clicked.
      def export_recipients_csv(broadcast_id)
        request("GET", "/v1/broadcasts/#{id(broadcast_id)}/recipients/export.csv", raw: true).force_encoding(Encoding::UTF_8)
      end
    end
  end
end
