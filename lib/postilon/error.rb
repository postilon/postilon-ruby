# frozen_string_literal: true

module Postilon
  # An error answered by the Postilon API: `{"error": {"code", "message"}}` with an HTTP status.
  # See https://postilon.com/docs/errors for the codes. Network failures are not wrapped: they raise
  # the error of Net::HTTP, such as Net::OpenTimeout or SocketError.
  class Error < StandardError
    # HTTP status, such as 403.
    attr_reader :status
    # Error code, such as `domain_not_verified`; `http_error` when the body was not a Postilon error.
    attr_reader :code
    # For `429 rate_limit_exceeded`: when the rate limit window resets, in Unix seconds. Retry after
    # this time.
    attr_reader :rate_limit_reset

    def initialize(status, code, message, rate_limit_reset: nil)
      super(message)
      @status = status
      @code = code
      @rate_limit_reset = rate_limit_reset
    end

    # @private Builds the error for a non-2xx Net::HTTPResponse.
    def self.from_response(response)
      status = response.code.to_i
      code = "http_error"
      message = "HTTP #{status}"
      error = begin
        parsed = JSON.parse(response.body.to_s, symbolize_names: true)
        parsed[:error] if parsed.is_a?(Hash)
      rescue JSON::ParserError
        nil
      end
      if error.is_a?(Hash) && error[:code].is_a?(String)
        code = error[:code]
        message = error[:message] if error[:message].is_a?(String) && !error[:message].empty?
      end
      reset = response["X-RateLimit-Reset"].to_i if status == 429 && code == "rate_limit_exceeded"
      new(status, code, message, rate_limit_reset: reset&.positive? ? reset : nil)
    end
  end
end
