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
