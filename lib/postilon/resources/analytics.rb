# frozen_string_literal: true

module Postilon
  module Resources
    class Analytics < Base
      # `GET /v1/analytics`: the workspace's emails per day, with `series`, `totals`, `rates`,
      # `domains`, `providers` (per mailbox provider), `tags`, `templates`, `links` (clicks per link)
      # and `bounces`. Takes `days` (default 30, at most 366) or `from` and `to`
      # (`YYYY-MM-DD`), `tz` (an IANA time zone), and the filters `status`, `source`, `stream`,
      # `domain`, `tag` (`name:value`, or a name) and `template_id`.
      def get(params = {}, **fields)
        request("GET", "/v1/analytics", query: merge(params, fields))
      end
    end
  end
end
