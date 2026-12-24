# frozen_string_literal: true

module Postilon
  module Resources
    # Email received on an inbound domain (https://postilon.com/docs/inbound).
    class Inbound < Base
      # `GET /v1/inbound`, newest first; `q` searches the subject, sender and recipient.
      # Takes `q`, `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/inbound", query: merge(params, fields))
      end

      # `GET /v1/inbound/{id}`, with its headers.
      def get(inbound_id)
        request("GET", "/v1/inbound/#{id(inbound_id)}")
      end

      # Attachment `index` (from 0, as in `attachments`), as a binary string.
      def attachment(inbound_id, index)
        request("GET", "/v1/inbound/#{id(inbound_id)}/attachments/#{Integer(index)}", raw: true)
      end

      # The message as received (RFC 5322).
      def raw(inbound_id)
        request("GET", "/v1/inbound/#{id(inbound_id)}/raw", raw: true)
      end

      # `POST /v1/inbound/{id}/forward`: sends the email on, with its attachments, to `to` (an address
      # or a list); answers go to its sender. `from` is an address on a verified domain; by default
      # the address that received the email, under its sender's name. Needs a live key.
      # `idempotency_key` is sent as the `Idempotency-Key` header.
      def forward(inbound_id, params = {}, idempotency_key: nil, **fields)
        request("POST", "/v1/inbound/#{id(inbound_id)}/forward", body: merge(params, fields), idempotency_key: idempotency_key)
      end
    end
  end
end
