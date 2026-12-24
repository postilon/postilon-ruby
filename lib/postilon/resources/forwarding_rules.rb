# frozen_string_literal: true

module Postilon
  module Resources
    # Rules that forward received email (https://postilon.com/docs/inbound#forwarding). Changing them
    # needs a live key.
    class ForwardingRules < Base
      # `recipient` (an address on an inbound domain, or `*@reply.acme.com` for every address there),
      # `forward_to` (an address or up to 5), `from_contains` and `subject_contains` (only emails whose
      # sender or subject contains the text) and `enabled` (default `true`).
      def create(params = {}, **fields)
        request("POST", "/v1/forwarding-rules", body: merge(params, fields))
      end

      # Every rule, in one list.
      def list
        request("GET", "/v1/forwarding-rules")
      end

      def get(rule_id)
        request("GET", "/v1/forwarding-rules/#{id(rule_id)}")
      end

      # Changes `from_contains`, `subject_contains`, `forward_to` or `enabled`.
      def update(rule_id, params = {}, **fields)
        request("PATCH", "/v1/forwarding-rules/#{id(rule_id)}", body: merge(params, fields))
      end

      def delete(rule_id)
        request("DELETE", "/v1/forwarding-rules/#{id(rule_id)}")
      end
    end
  end
end
