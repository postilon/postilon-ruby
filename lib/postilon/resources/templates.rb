# frozen_string_literal: true

module Postilon
  module Resources
    class Templates < Base
      def create(params = {}, **fields)
        request("POST", "/v1/templates", body: merge(params, fields))
      end

      # Takes `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/templates", query: merge(params, fields))
      end

      def get(template_id)
        request("GET", "/v1/templates/#{id(template_id)}")
      end

      # Changes the draft; emails keep using the published version until `publish`. Fields left out
      # (or empty) keep their current value; `variables` replaces the list (`[]` clears it).
      def update(template_id, params = {}, **fields)
        request("PATCH", "/v1/templates/#{id(template_id)}", body: merge(params, fields))
      end

      # Publishes the draft: emails sent from then on use it.
      def publish(template_id)
        request("POST", "/v1/templates/#{id(template_id)}/publish")
      end

      # Copies the draft into a new draft template named "<name> (copy)".
      def duplicate(template_id)
        request("POST", "/v1/templates/#{id(template_id)}/duplicate")
      end

      # The versions the template was published in, newest first, without their content; the newest 50
      # are kept.
      # Takes `limit` and `offset`.
      def list_versions(template_id, params = {}, **fields)
        request("GET", "/v1/templates/#{id(template_id)}/versions", query: merge(params, fields))
      end

      def get_version(template_id, version)
        request("GET", "/v1/templates/#{id(template_id)}/versions/#{Integer(version)}")
      end

      # Copies a version into the draft, replacing it; emails use it once the draft is published.
      def restore_version(template_id, version)
        request("POST", "/v1/templates/#{id(template_id)}/versions/#{Integer(version)}/restore")
      end

      # Lets one of your customers edit the template inside your product: put the session's `url` in an
      # iframe. Takes `origins` (the sites that may show it), `customer`, `can_publish` and
      # `expires_in` (seconds). Call it from your server, for the person who is signed in there. Needs a
      # Scale plan.
      def create_editor_session(template_id, params = {}, **fields)
        request("POST", "/v1/templates/#{id(template_id)}/editor-sessions", body: merge(params, fields))
      end

      # Ends an editor session at once.
      def delete_editor_session(template_id, session_id)
        request("DELETE", "/v1/templates/#{id(template_id)}/editor-sessions/#{id(session_id)}")
      end

      def delete(template_id)
        request("DELETE", "/v1/templates/#{id(template_id)}")
      end
    end
  end
end
