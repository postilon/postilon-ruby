# frozen_string_literal: true

module Postilon
  module Resources
    class Workspaces < Base
      # `GET /v1/workspaces/usage`: `domains`, `domains_limit` (`-1` for no limit),
      # `api_rate_limit` (requests per second), `members` and `invited`.
      def usage
        request("GET", "/v1/workspaces/usage")
      end

      # `GET /v1/workspaces/audit-log`: who changed what, and who signed in, newest first; kept for a
      # year. Takes `type` (the part of the action before the dot), `actor` (a user ID, or `api`),
      # `days` (1, 7, 30, 90 or 365), `from`, `to`, `tz`, `limit` and `offset`. Needs a key with the
      # scope `custom` and the permission `audit_log: read`, which an Owner or Admin makes in the dashboard.
      def list_audit_log(params = {}, **fields)
        request("GET", "/v1/workspaces/audit-log", query: merge(params, fields))
      end
    end
  end
end
