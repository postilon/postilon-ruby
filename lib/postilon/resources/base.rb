# frozen_string_literal: true

require "erb"

module Postilon
  module Resources
    # @private
    class Base
      def initialize(client)
        @client = client
      end

      private

      def request(verb, path, **options)
        @client.request(verb, path, **options)
      end

      # The fields of a request, given as keywords or as a hash.
      def merge(params, fields, empty: {})
        all = params.merge(fields)
        all.empty? ? empty : all
      end

      # Posts a CSV as a file, with `params` as the form's other fields; those that are not text are sent as JSON.
      def import_csv(path, csv, params, filename)
        form = params.compact.map do |name, value|
          [name.to_s, value.is_a?(String) || value.is_a?(Symbol) ? value.to_s : JSON.generate(value)]
        end
        boundary = "postilon-#{SecureRandom.hex(16)}"
        body = +"".b
        form.each { |name, value| body << "--#{boundary}\r\nContent-Disposition: form-data; name=\"#{name}\"\r\n\r\n#{value}\r\n".b }
        filename = filename.gsub(/[\r\n]/, " ").gsub(/["\\]/) { |c| "\\#{c}" }
        body << "--#{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"#{filename}\"\r\nContent-Type: text/csv\r\n\r\n".b
        body << csv.b << "\r\n--#{boundary}--\r\n".b
        request("POST", path, body: body, content_type: "multipart/form-data; boundary=#{boundary}")
      end

      # An ID, name or address as one segment of a path. Without one, the path would name the whole
      # collection.
      def id(value)
        value = value.to_s
        raise ArgumentError, "Postilon: an ID is required" if value.empty?

        ERB::Util.url_encode(value)
      end
    end
  end
end
