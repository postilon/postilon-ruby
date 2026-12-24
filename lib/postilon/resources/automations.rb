# frozen_string_literal: true

module Postilon
  module Resources
    # Emails sent on their own when an event, segment or property change starts a run (https://postilon.com/docs/automations).
    class Automations < Base
      # Creates a draft: `name`, `trigger` and `steps`; with `status` `active`, it is activated too.
      def create(params = {}, **fields)
        request("POST", "/v1/automations", body: merge(params, fields))
      end

      # Newest first, without step content.
      # Takes `status`, `limit` and `offset`.
      def list(params = {}, **fields)
        request("GET", "/v1/automations", query: merge(params, fields))
      end

      # With `stats` of its runs and emails.
      def get(automation_id)
        request("GET", "/v1/automations/#{id(automation_id)}")
      end

      # Changes a draft or paused automation; of an active one, only `name`.
      def update(automation_id, params = {}, **fields)
        request("PATCH", "/v1/automations/#{id(automation_id)}", body: merge(params, fields))
      end

      # Deletes the automation and its runs.
      def delete(automation_id)
        request("DELETE", "/v1/automations/#{id(automation_id)}")
      end

      # Copies the automation, without its runs, into a new draft named "<name> (copy)".
      def duplicate(automation_id)
        request("POST", "/v1/automations/#{id(automation_id)}/duplicate")
      end

      # Checks the automation and turns it on.
      def activate(automation_id)
        request("POST", "/v1/automations/#{id(automation_id)}/activate")
      end

      # Stops new runs; runs in progress wait.
      def pause(automation_id)
        request("POST", "/v1/automations/#{id(automation_id)}/pause")
      end

      # Sends a `send_email` step, in any branch, as a test to up to 5 addresses:
      # `to: ["you@acme.com"], payload: { plan: "free" }`, `payload` filling `{{ event.* }}`.
      def test_step(automation_id, step_key, params = {}, **fields)
        request("POST", "/v1/automations/#{id(automation_id)}/steps/#{id(step_key)}/test", body: merge(params, fields))
      end

      # The automation's runs, newest first.
      # Takes `status` (comma-separated, such as `running,failed`), `limit` and `offset`.
      def list_runs(automation_id, params = {}, **fields)
        request("GET", "/v1/automations/#{id(automation_id)}/runs", query: merge(params, fields))
      end

      # One run, with the steps it went through.
      def get_run(automation_id, run_id)
        request("GET", "/v1/automations/#{id(automation_id)}/runs/#{id(run_id)}")
      end

      # Cancels a running or `quota_exceeded` run.
      def cancel_run(automation_id, run_id)
        request("POST", "/v1/automations/#{id(automation_id)}/runs/#{id(run_id)}/cancel")
      end

      # Retries a run without sending the event again; the automation must be active. A `failed` run is
      # retried once, within 30 days, if it sent no email, as a new run from the trigger (`retry_of`); a
      # `quota_exceeded` run goes on at once (402 `card_required`, or 429 `marketing_limit_reached` while
      # what held it is there). Returns the run that goes on. It can send real email.
      def retry_run(automation_id, run_id)
        request("POST", "/v1/automations/#{id(automation_id)}/runs/#{id(run_id)}/retry")
      end
    end
  end
end
