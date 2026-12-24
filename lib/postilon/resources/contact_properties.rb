# frozen_string_literal: true

module Postilon
  module Resources
    # The workspace's own contact fields (https://postilon.com/docs/audience#properties).
    class ContactProperties < Base
      # `key` (letters, digits and underscores), `type` (`string`, `number` or `boolean`) and an
      # optional `fallback_value`.
      def create(params = {}, **fields)
        request("POST", "/v1/contact-properties", body: merge(params, fields))
      end

      # Every property, in one list.
      def list
        request("GET", "/v1/contact-properties")
      end

      def get(property_id)
        request("GET", "/v1/contact-properties/#{id(property_id)}")
      end

      # Changes the `fallback_value`.
      def update(property_id, params = {}, **fields)
        request("PATCH", "/v1/contact-properties/#{id(property_id)}", body: merge(params, fields))
      end

      # Deletes the property and every contact's value for it.
      def delete(property_id)
        request("DELETE", "/v1/contact-properties/#{id(property_id)}")
      end
    end
  end
end
