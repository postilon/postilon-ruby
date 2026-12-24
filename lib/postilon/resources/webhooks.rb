# frozen_string_literal: true

module Postilon
  module Resources
    class Webhooks < Base
      # The response's `signing_secret` is the key for `verify_signature`.
      def create(params = {}, **fields)
        request("POST", "/v1/webhooks", body: merge(params, fields))
      end

      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/webhooks", query: merge(params, fields))
      end

      def get(webhook_id)
        request("GET", "/v1/webhooks/#{id(webhook_id)}")
      end

      def update(webhook_id, params = {}, **fields)
        request("PATCH", "/v1/webhooks/#{id(webhook_id)}", body: merge(params, fields))
      end

      def delete(webhook_id)
        request("DELETE", "/v1/webhooks/#{id(webhook_id)}")
      end

      # Sends a `webhook.test` event to the endpoint.
      def test(webhook_id)
        request("POST", "/v1/webhooks/#{id(webhook_id)}/test")
      end

      # `GET /v1/webhooks/events`: the event types an endpoint can subscribe to.
      def list_event_types
        request("GET", "/v1/webhooks/events")
      end

      # Recent deliveries, optionally of one endpoint (`webhook_id`).
      # Takes `webhook_id`, `limit` and `offset`.
      def list_deliveries(params = {}, **fields)
        request("GET", "/v1/webhooks/deliveries", query: merge(params, fields))
      end

      # Sends a delivery again, as a new delivery.
      def replay_delivery(delivery_id)
        request("POST", "/v1/webhooks/deliveries/#{id(delivery_id)}/replay")
      end

      # See Postilon::Webhook.verify_signature.
      def verify_signature(raw_body, header, secret, tolerance: 300)
        Webhook.verify_signature(raw_body, header, secret, tolerance: tolerance)
      end
    end
  end
end
