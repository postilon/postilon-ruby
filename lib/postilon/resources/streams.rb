# frozen_string_literal: true

module Postilon
  module Resources
    # Sending streams keep kinds of email apart, such as receipts and password resets, each with its
    # own suppressions. `transactional` is the default stream and cannot be changed or deleted.
    class Streams < Base
      # Every stream, in one list.
      def list
        request("GET", "/v1/streams")
      end

      # `name` is 1 to 32 lowercase letters, digits or hyphens; `description` is optional.
      def create(params = {}, **fields)
        request("POST", "/v1/streams", body: merge(params, fields))
      end

      def get(name)
        request("GET", "/v1/streams/#{id(name)}")
      end

      # Changes the `description`.
      def update(name, params = {}, **fields)
        request("PATCH", "/v1/streams/#{id(name)}", body: merge(params, fields))
      end

      # Fails with `409 stream_in_use` while an active API key sends in the stream.
      def delete(name)
        request("DELETE", "/v1/streams/#{id(name)}")
      end
    end
  end
end
