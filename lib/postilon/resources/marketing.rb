# frozen_string_literal: true

module Postilon
  module Resources
    # The marketing plan's usage, and the settings broadcasts share.
    class Marketing < Base
      # Contacts, segments and broadcast emails this month against the plan,
      # `automation_runs_this_month`, `card_saved` and `available`.
      def usage
        request("GET", "/v1/marketing/usage")
      end

      # The postal address broadcasts show (`postal_address`).
      def get_settings
        request("GET", "/v1/marketing/settings")
      end

      # `postal_address: …`.
      def update_settings(params = {}, **fields)
        request("PUT", "/v1/marketing/settings", body: merge(params, fields))
      end
    end
  end
end
