# frozen_string_literal: true

module Postilon
  module Resources
    # The workspace's credits. Credits are bought in the dashboard.
    class Credits < Base
      # `GET /v1/credits`: `plan` (its `id`, `emails`, `used`, `resets_at`), `credit_balance`, `next_expiry` (`at` and `credits`, or nil),
      # `live_sent_24h` (live recipients in the last 24 hours) and `monthly_usage`. Takes `tz`
      # (an IANA time zone for the months).
      def get(params = {}, **fields)
        request("GET", "/v1/credits", query: merge(params, fields))
      end

      # `GET /v1/credits/ledger`: every change of the balance, newest first.
      # Takes `limit` and `offset`.
      def list_ledger(params = {}, **fields)
        request("GET", "/v1/credits/ledger", query: merge(params, fields))
      end
    end
  end
end
