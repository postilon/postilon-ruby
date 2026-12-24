# frozen_string_literal: true

module Postilon
  module Resources
    class Files < Base
      # Uploads an attachment to reuse in many emails as `file_id: …`. `content` is the file
      # in Base64, such as `Base64.strict_encode64(File.binread(path))`.
      def upload(params = {}, **fields)
        request("POST", "/v1/files", body: merge(params, fields))
      end

      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/files", query: merge(params, fields))
      end

      def delete(file_id)
        request("DELETE", "/v1/files/#{id(file_id)}")
      end
    end
  end
end
