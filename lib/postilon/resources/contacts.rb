# frozen_string_literal: true

module Postilon
  module Resources
    # The people broadcasts go to (https://postilon.com/docs/audience). A contact is named by its ID
    # or its email address.
    class Contacts < Base
      # `email`, with optional `first_name`, `last_name`, `language`, `unsubscribed`, `properties`,
      # `segments` (`[{ id: "seg_…" }]`) and `topics` (`[{ id: "top_…", subscription: "opt_in" }]`).
      def create(params = {}, **fields)
        request("POST", "/v1/contacts", body: merge(params, fields))
      end

      # Newest first; `q` searches the address and names, `segment_id` keeps one segment's contacts.
      # Takes `q`, `segment_id`, `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/contacts", query: merge(params, fields))
      end

      # `GET /v1/contacts/export.csv`: every contact as CSV text, oldest first, with one column per property.
      def export_csv
        request("GET", "/v1/contacts/export.csv", raw: true).force_encoding(Encoding::UTF_8)
      end

      def get(contact)
        request("GET", "/v1/contacts/#{id(contact)}")
      end

      # Changes only the fields given; `properties` are merged, and a `nil` value removes one.
      def update(contact, params = {}, **fields)
        request("PATCH", "/v1/contacts/#{id(contact)}", body: merge(params, fields))
      end

      def delete(contact)
        request("DELETE", "/v1/contacts/#{id(contact)}")
      end

      # The contact's segments.
      def list_segments(contact)
        request("GET", "/v1/contacts/#{id(contact)}/segments")
      end

      def add_to_segment(contact, segment_id)
        request("POST", "/v1/contacts/#{id(contact)}/segments/#{id(segment_id)}")
      end

      def remove_from_segment(contact, segment_id)
        request("DELETE", "/v1/contacts/#{id(contact)}/segments/#{id(segment_id)}")
      end

      # The contact's subscription to every topic.
      def list_topics(contact)
        request("GET", "/v1/contacts/#{id(contact)}/topics")
      end

      # The changes of the contact's subscriptions, newest first: when and how it opted in or out.
      # Takes `limit` and `offset`.
      def list_consents(contact, params = {}, **fields)
        request("GET", "/v1/contacts/#{id(contact)}/consents", query: merge(params, fields))
      end

      # `topics: [{ id: "top_…", subscription: "opt_in" or "opt_out" }]`.
      def update_topics(contact, params = {}, **fields)
        request("PATCH", "/v1/contacts/#{id(contact)}/topics", body: merge(params, fields))
      end

      # `POST /v1/contacts/imports`: imports the text of a CSV with a header row, all or nothing. Takes
      # `column_map`, `on_conflict` (`upsert` or `skip`), `segments` and `topics`.
      #
      #   client.contacts.import(File.read("contacts.csv"), segments: [{ id: "seg_…" }])
      def import(csv, params = {}, filename: "contacts.csv", **fields)
        form = merge(params, fields).compact.map do |name, value|
          [name.to_s, value.is_a?(String) || value.is_a?(Symbol) ? value.to_s : JSON.generate(value)]
        end
        boundary = "postilon-#{SecureRandom.hex(16)}"
        body = +"".b
        form.each { |name, value| body << "--#{boundary}\r\nContent-Disposition: form-data; name=\"#{name}\"\r\n\r\n#{value}\r\n".b }
        filename = filename.gsub(/[\r\n]/, " ").gsub(/["\\]/) { |c| "\\#{c}" }
        body << "--#{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"#{filename}\"\r\nContent-Type: text/csv\r\n\r\n".b
        body << csv.b << "\r\n--#{boundary}--\r\n".b
        request("POST", "/v1/contacts/imports", body: body, content_type: "multipart/form-data; boundary=#{boundary}")
      end

      # Recent imports.
      def list_imports
        request("GET", "/v1/contacts/imports")
      end

      def get_import(import_id)
        request("GET", "/v1/contacts/imports/#{id(import_id)}")
      end
    end
  end
end
