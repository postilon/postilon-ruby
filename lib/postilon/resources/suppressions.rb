# frozen_string_literal: true

module Postilon
  module Resources
    class Suppressions < Base
      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/suppressions", query: merge(params, fields))
      end

      # `email_address`, with optional `reason` (default `manual`) and `stream` (left out: every stream).
      def create(params = {}, **fields)
        request("POST", "/v1/suppressions", body: merge(params, fields))
      end

      # Removes a suppression (`sup_…`), so the address can be sent to again.
      def delete(suppression_id)
        request("DELETE", "/v1/suppressions/#{id(suppression_id)}")
      end
    end
  end
end
