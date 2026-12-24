# frozen_string_literal: true

module Postilon
  module Resources
    # Groups of contacts that broadcasts go to (https://postilon.com/docs/audience#segments).
    class Segments < Base
      # `name`, and `conditions` for a dynamic segment, which holds the contacts that meet them:
      # `{ type: "rule", field: "contact.properties.plan", operator: "eq", value: "pro" }`.
      def create(params = {}, **fields)
        request("POST", "/v1/segments", body: merge(params, fields))
      end

      # Every segment, with its `contact_count`, in one list.
      def list
        request("GET", "/v1/segments")
      end

      def get(segment_id)
        request("GET", "/v1/segments/#{id(segment_id)}")
      end

      # How many contacts meet `conditions` now (`contact_count`), without creating a segment.
      def preview(conditions)
        request("POST", "/v1/segments/preview", body: { conditions: conditions })
      end

      # Renames the segment, or replaces a dynamic segment's `conditions`.
      def update(segment_id, params = {}, **fields)
        request("PATCH", "/v1/segments/#{id(segment_id)}", body: merge(params, fields))
      end

      # Deletes the segment; its contacts stay.
      def delete(segment_id)
        request("DELETE", "/v1/segments/#{id(segment_id)}")
      end

      # The segment's contacts, newest first.
      # Takes `q`, `limit` and `offset`.
      def list_contacts(segment_id, params = {}, **fields)
        request("GET", "/v1/segments/#{id(segment_id)}/contacts", query: merge(params, fields))
      end
    end
  end
end
