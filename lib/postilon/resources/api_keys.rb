# frozen_string_literal: true

module Postilon
  module Resources
    # API keys of the workspace. A key cannot create one that may do more than itself.
    class ApiKeys < Base
      # `POST /v1/api-keys`: `name`, and optionally `scope` (`full_access`, `sending_access`, or
      # `custom` with `permissions` such as `{ emails: "write", domains: "read" }`), `environment`
      # (`live` or `test`), `expires_in_days`, `domain_id` and `stream`. Returns `api_key` and
      # `token`, the key itself, shown only this once.
      def create(params = {}, **fields)
        request("POST", "/v1/api-keys", body: merge(params, fields))
      end

      # Keys without their secret.
      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/api-keys", query: merge(params, fields))
      end

      # Stops the key until it is resumed.
      def pause(api_key_id)
        request("POST", "/v1/api-keys/#{id(api_key_id)}/pause")
      end

      # Lets a paused key work again. A restricted key cannot resume one that may do more.
      def resume(api_key_id)
        request("POST", "/v1/api-keys/#{id(api_key_id)}/resume")
      end

      # Stops the key at once, for good; it stays listed as `revoked`.
      def revoke(api_key_id)
        request("POST", "/v1/api-keys/#{id(api_key_id)}/revoke")
      end

      def delete(api_key_id)
        request("DELETE", "/v1/api-keys/#{id(api_key_id)}")
      end
    end
  end
end
