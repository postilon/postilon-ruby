# frozen_string_literal: true

require "openssl"

module Postilon
  module Webhook
    # Checks the `X-Postilon-Signature` header of a webhook request: `t=<unix>,v1=<hex>`, where `v1`
    # is the HMAC-SHA256 of `"<t>.<raw body>"` keyed with the endpoint's signing secret. Pass the body
    # exactly as received (`request.raw_post` in Rails), before any JSON parsing. Returns false, never
    # raises, for a missing or malformed header, a wrong signature or a timestamp more than
    # +tolerance+ seconds away from now.
    def self.verify_signature(raw_body, header, secret, tolerance: 300)
      return false if header.nil? || secret.nil? || secret.empty?

      timestamp = nil
      signatures = []
      header.split(",").each do |part|
        key, value = part.split("=", 2).map(&:strip)
        if key == "t"
          timestamp = value
        elsif key == "v1" && value.to_s.match?(/\A\h{64}\z/)
          signatures << value.downcase
        end
      end
      return false unless timestamp.to_s.match?(/\A\d+\z/)
      return false if (Time.now.to_i - timestamp.to_i).abs > tolerance

      expected = OpenSSL::HMAC.hexdigest("SHA256", secret, "#{timestamp}.".b + raw_body.to_s.b)
      signatures.any? { |signature| same?(expected, signature) }
    end

    # Compares two strings of the same length in constant time.
    def self.same?(a, b)
      a.bytes.zip(b.bytes).reduce(0) { |diff, (x, y)| diff | (x ^ y) }.zero?
    end
    private_class_method :same?
  end
end
