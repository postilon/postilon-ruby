# frozen_string_literal: true

module Postilon
  module Resources
    class Domains < Base
      def create(params = {}, **fields)
        request("POST", "/v1/domains", body: merge(params, fields))
      end

      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/domains", query: merge(params, fields))
      end

      def get(domain_id)
        request("GET", "/v1/domains/#{id(domain_id)}")
      end

      # Checks the domain's DNS records now.
      def verify(domain_id)
        request("POST", "/v1/domains/#{id(domain_id)}/verify")
      end

      # `links` at which the owner of the domain approves adding its missing DNS records, when its DNS is
      # at Cloudflare; `supported` is false otherwise.
      def get_connect_link(domain_id)
        request("GET", "/v1/domains/#{id(domain_id)}/connect-link")
      end

      # The records DNS does not have yet as a zone file (BIND's format), to import at a DNS provider.
      def get_zone_file(domain_id)
        request("GET", "/v1/domains/#{id(domain_id)}/zone-file", raw: true).force_encoding(Encoding::UTF_8)
      end

      # `GET /v1/domains/{id}/dmarc`: what mail providers reported about the mail sent in the domain's
      # name, by sender, and its DMARC record. Takes `days`: 7, 30 (the default) or 90.
      def get_dmarc_report(domain_id, params = {}, **fields)
        request("GET", "/v1/domains/#{id(domain_id)}/dmarc", query: merge(params, fields))
      end

      # Turns open or click tracking on or off, or inbound email (`inbound_domain`, `''` for off).
      def update(domain_id, params = {}, **fields)
        request("PATCH", "/v1/domains/#{id(domain_id)}", body: merge(params, fields))
      end

      def delete(domain_id)
        request("DELETE", "/v1/domains/#{id(domain_id)}")
      end

      # `GET /v1/domains/{id}/tracking`: the custom tracking subdomain, with `hostname`, `status`
      # (`pending`, `active` or `failed`), `record` (the CNAME to add) and `error`.
      def get_tracking(domain_id)
        request("GET", "/v1/domains/#{id(domain_id)}/tracking")
      end

      # `PUT /v1/domains/{id}/tracking`: sets the tracking subdomain, such as `subdomain: "links"`.
      def set_tracking(domain_id, params = {}, **fields)
        request("PUT", "/v1/domains/#{id(domain_id)}/tracking", body: merge(params, fields))
      end

      # Checks the tracking subdomain's CNAME again now.
      def verify_tracking(domain_id)
        request("POST", "/v1/domains/#{id(domain_id)}/tracking/verify")
      end

      def delete_tracking(domain_id)
        request("DELETE", "/v1/domains/#{id(domain_id)}/tracking")
      end
    end
  end
end
