# frozen_string_literal: true

module Postilon
  module Resources
    # Signup forms that add people to the Audience (https://postilon.com/docs/forms).
    class Forms < Base
      # `name`, and for example `title`, `fields` (each with `key`, `label` and `required`),
      # `segment_ids`, `topic_ids`, and `confirmation` with the `from` of the double opt-in email,
      # which is on unless `double_opt_in` is `false`.
      def create(params = {}, **fields)
        request("POST", "/v1/forms", body: merge(params, fields))
      end

      # Every form, in one list.
      def list
        request("GET", "/v1/forms")
      end

      def get(form_id)
        request("GET", "/v1/forms/#{id(form_id)}")
      end

      def update(form_id, params = {}, **fields)
        request("PATCH", "/v1/forms/#{id(form_id)}", body: merge(params, fields))
      end

      # Deletes the form and its signups; the contacts stay.
      def delete(form_id)
        request("DELETE", "/v1/forms/#{id(form_id)}")
      end

      # Who signed up, newest first: one entry per email address.
      # Takes `status` (`pending` or `confirmed`), `limit` and `offset`.
      def list_submissions(form_id, params = {}, **fields)
        request("GET", "/v1/forms/#{id(form_id)}/submissions", query: merge(params, fields))
      end
    end
  end
end
