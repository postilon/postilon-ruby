# frozen_string_literal: true

module Postilon
  module Resources
    class Suppressions < Base
      # Takes `q` (addresses that contain a text), `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/suppressions", query: merge(params, fields))
      end

      # `email_address`, with optional `reason` (default `manual`) and `stream` (left out: every stream).
      def create(params = {}, **fields)
        request("POST", "/v1/suppressions", body: merge(params, fields))
      end

      # `POST /v1/suppressions/import`: adds the addresses of a CSV, all or nothing. Of its columns, `email`
      # is needed, and `reason` and `stream` are read; a file with only addresses, one on each line, needs no
      # header row. Takes `reason` (default `manual`) and `stream`, for rows that have none. Addresses
      # already on the list stay as they are, and no `suppression.added` events are sent.
      #
      #   client.suppressions.import(File.read("suppressions.csv"), reason: "hard_bounce")
      def import(csv, params = {}, filename: "suppressions.csv", **fields)
        import_csv("/v1/suppressions/import", csv, merge(params, fields), filename)
      end

      # `GET /v1/suppressions/export.csv`: every suppression as CSV text, oldest first, with the columns an import reads.
      def export_csv
        request("GET", "/v1/suppressions/export.csv", raw: true).force_encoding(Encoding::UTF_8)
      end

      # Removes a suppression (`sup_…`), so the address can be sent to again.
      def delete(suppression_id)
        request("DELETE", "/v1/suppressions/#{id(suppression_id)}")
      end
    end
  end
end
