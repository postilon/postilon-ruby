# frozen_string_literal: true

module Postilon
  module Resources
    # Custom events that start automations (https://postilon.com/docs/automations). An event is named by its ID or name.
    class Events < Base
      # `POST /v1/events/send`: `event`, `email` or `contact_id`, and `payload`; every active
      # automation triggered by the event starts a run. `idempotency_key` is sent as the
      # `Idempotency-Key` header: for 24 hours, the same key for the same event and contact starts
      # nothing more.
      def send(params = {}, idempotency_key: nil, **fields)
        request("POST", "/v1/events/send", body: merge(params, fields), idempotency_key: idempotency_key)
      end

      # Adds an event: `name`, with an optional `schema`.
      def create(params = {}, **fields)
        request("POST", "/v1/events", body: merge(params, fields))
      end

      # Every event, with `received_30d` and `last_received_at`, in one list.
      def list
        request("GET", "/v1/events")
      end

      def get(event)
        request("GET", "/v1/events/#{id(event)}")
      end

      # Replaces the event's `schema`.
      def update(event, params = {}, **fields)
        request("PATCH", "/v1/events/#{id(event)}", body: merge(params, fields))
      end

      def delete(event)
        request("DELETE", "/v1/events/#{id(event)}")
      end
    end
  end
end
