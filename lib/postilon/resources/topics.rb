# frozen_string_literal: true

module Postilon
  module Resources
    # The kinds of email contacts subscribe to or leave (https://postilon.com/docs/audience#topics).
    class Topics < Base
      # `name`, `description`, `default_subscription` (`opt_in` or `opt_out`, cannot change later)
      # and `visibility` (`public` or `private`).
      def create(params = {}, **fields)
        request("POST", "/v1/topics", body: merge(params, fields))
      end

      # Every topic, in one list.
      def list
        request("GET", "/v1/topics")
      end

      def get(topic_id)
        request("GET", "/v1/topics/#{id(topic_id)}")
      end

      def update(topic_id, params = {}, **fields)
        request("PATCH", "/v1/topics/#{id(topic_id)}", body: merge(params, fields))
      end

      def delete(topic_id)
        request("DELETE", "/v1/topics/#{id(topic_id)}")
      end
    end
  end
end
