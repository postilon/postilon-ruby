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

      # Gives the endpoint a new `signing_secret`. The old one signs too for `keep_old_hours` (0 to 24, 24 by
      # default), so you can put the new one in place without refusing a request.
      def rotate_secret(webhook_id, params = {}, **fields)
        request("POST", "/v1/webhooks/#{id(webhook_id)}/rotate-secret", body: merge(params, fields))
      end

      # Sends a `webhook.test` event to the endpoint.
      def test(webhook_id)
        request("POST", "/v1/webhooks/#{id(webhook_id)}/test")
      end

      # `GET /v1/webhooks/events`: the event types an endpoint can subscribe to.
      def list_event_types
        request("GET", "/v1/webhooks/events")
      end

      # Recent deliveries, optionally of one endpoint (`webhook_id`) or with one `status`.
      # Takes `webhook_id`, `status` (`pending`, `delivered` or `failed`), `limit` and `offset`.
      def list_deliveries(params = {}, **fields)
        request("GET", "/v1/webhooks/deliveries", query: merge(params, fields))
      end

      # Queues the endpoint's failed deliveries again, the oldest first and at most 10,000 in one call;
      # `queued` in the answer says how many. Test events stay failed.
      def replay_failed(webhook_id)
        request("POST", "/v1/webhooks/#{id(webhook_id)}/replay-failed")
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
