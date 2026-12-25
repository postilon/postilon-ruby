# postilon

Ruby client for the [Postilon](https://postilon.com) transactional email API. Ruby 3.0 or later, no dependencies.

Full API documentation: [postilon.com/docs](https://postilon.com/docs).

## Install

```bash
bundle add postilon
```

Without Bundler: `gem install postilon`.

## Send an email

Create an API key in the dashboard under **API Keys**, and keep it in an environment variable.

```ruby
require "postilon"

postilon = Postilon::Client.new(ENV.fetch("POSTILON_API_KEY"))

email = postilon.emails.send(
  from: "Acme <hello@acme.com>",
  to: "jane@example.com",
  subject: "Your sign-in code",
  html: "<p>Your code is <strong>482913</strong>.</p>",
  text: "Your code is 482913."
)
email[:id] # "msg_…"
```

Fields have the API's own names, given as keywords or as a hash, and every method returns the JSON response as a Hash with symbol keys. `send` takes every field of [`POST /v1/emails`](https://postilon.com/docs/sending): `cc`, `bcc`, `reply_to` (one address or a list), `headers`, `tags`, `attachments`, `template_id` with `variables` or, as in Resend, `template: { id: …, variables: { … } }`, `scheduled_at` and `stream`.

`Postilon::Client.new(key, base_url: "http://localhost:8080")` changes the API address, and `timeout: 10` the seconds to wait for the network (30 by default). One client can be shared between threads.

In Rails, make the client once, in an initializer:

```ruby
# config/initializers/postilon.rb
POSTILON = Postilon::Client.new(ENV.fetch("POSTILON_API_KEY"))
```

To send Action Mailer's email through Postilon, use its [SMTP settings](https://postilon.com/docs/frameworks#ruby-on-rails); that needs no gem.

## Test keys

`ps_test_…` keys are for development: emails are accepted, rendered and reported like real ones, but nothing is delivered and nothing counts toward your plan, and any `from` address works. `ps_live_…` keys send real mail from a [verified domain](https://postilon.com/docs/domains).

## Idempotency

Pass an idempotency key, such as the order or event ID the email is for, so a retried request never sends twice:

```ruby
postilon.emails.send(
  from: "billing@acme.com", to: "jane@example.com", subject: "Receipt for order #123", text: "Thanks.",
  idempotency_key: "receipt-order-123"
)
```

A retry with the same key and body returns the original response. The same key with a different body fails with `409 idempotency_key_reused`, so use one key per email.

## Errors

When the API answers with an error, the call raises `Postilon::Error` with the HTTP `status`, the `code` and the message ([list of codes](https://postilon.com/docs/errors)). A network failure or timeout raises Ruby's own error, such as `Net::ReadTimeout`. The client never retries by itself.

```ruby
begin
  postilon.emails.send(from: "hello@acme.com", to: "jane@example.com", subject: "Hi", text: "Hi")
rescue Postilon::Error => e
  if e.code == "rate_limit_exceeded"
    e.rate_limit_reset # when the window resets, in Unix seconds
  else
    warn "#{e.status} #{e.code}: #{e.message}" # 403 domain_not_verified: …
  end
end
```

## Batch and scheduling

`send_batch` sends up to 1,000 emails in one request, by default all or nothing. Give a list of emails, or shared content with a `batch` of recipients:

```ruby
result = postilon.emails.send_batch(
  [
    { from: "Acme <hello@acme.com>", to: "jane@example.com", subject: "Your receipt", html: "<p>Thanks.</p>" },
    { from: "Acme <news@acme.com>", to: "omar@example.com", template_id: "tmpl_…", scheduled_at: "tomorrow at 9am" }
  ],
  batch_validation: "permissive" # leaves out an email that fails a check and sends the others
)
result[:data]   # an :id per accepted email
result[:errors] # the :index and :message of those left out
```

`scheduled_at` is a time (`1.hour.from_now.iso8601` in Rails) or a phrase such as `"in 1 hour"`, at most 30 days ahead. `emails.update(id, scheduled_at: …)` moves a scheduled email and `emails.cancel(id)` cancels it.

## Attachments

```ruby
file = postilon.files.upload(filename: "terms.pdf", content_type: "application/pdf", content: [File.binread("terms.pdf")].pack("m0"))

postilon.emails.send(
  from: "Acme <hello@acme.com>", to: "jane@example.com", subject: "Welcome", html: '<img src="cid:logo" alt="Acme">',
  attachments: [
    { file_id: file[:id] },
    { filename: "logo.png", content_type: "image/png", content: [File.binread("logo.png")].pack("m0"), content_id: "logo" }
  ]
)
```

`[…].pack("m0")` is Base64. An attachment can also be the public URL of a file: `{ path: "https://acme.com/terms.pdf" }`.

## Verify webhooks

Each webhook request carries `X-Postilon-Signature: t=<unix>,v1=<hex>`. Verify it against the **raw** body, before any JSON parsing, with the endpoint's signing secret (`whsec_…`, returned when the endpoint is created). Signatures older than 5 minutes are refused; change that with `tolerance:`, in seconds. In Rails:

```ruby
class PostilonWebhooksController < ActionController::API
  def create
    signature = request.headers["X-Postilon-Signature"]
    return head :bad_request unless Postilon::Webhook.verify_signature(request.raw_post, signature, ENV.fetch("POSTILON_WEBHOOK_SECRET"))

    event = JSON.parse(request.raw_post, symbolize_names: true)
    # event[:type] is "email.bounced", …; event[:data] has the email
    head :ok
  end
end
```

Answer with a `2xx` within 8 seconds and do slow work afterwards. Events can arrive more than once and out of order, so use the event's `id` to ignore duplicates. See [Webhooks](https://postilon.com/docs/webhooks).

## Resources

| Resource | Methods |
| --- | --- |
| `emails` | `send(params, idempotency_key:)`, `send_batch(params, idempotency_key:, batch_validation:)`, `get(email_id)`, `list(params)`, `list_events(params)` (the events of all emails, in order), `update(email_id, params)`, `cancel(email_id)`, `resend(email_id, params, idempotency_key:)` ([send an email again](https://postilon.com/docs/sending#send-an-email-again)), `check(params)`, `validate(email)` and `validate_batch(emails)` (whether an address can receive mail; 40 credits each), `share(email_id)` (a link that shows the email for 48 hours), `export_csv(params)` |
| `domains` | `create(params)`, `list(params)`, `get(domain_id)`, `verify(domain_id)`, `get_connect_link(domain_id)`, `get_zone_file(domain_id)`, `get_dmarc_report(domain_id, params)`, `update(domain_id, params)`, `delete(domain_id)`, `get_tracking(domain_id)`, `set_tracking(domain_id, params)`, `verify_tracking(domain_id)`, `delete_tracking(domain_id)` |
| `templates` | `create(params)`, `list(params)`, `get(template_id)`, `update(template_id, params)`, `publish(template_id)`, `duplicate(template_id)`, `list_versions(template_id, params)`, `get_version(template_id, version)`, `restore_version(template_id, version)`, `create_editor_session(template_id, params)` and `delete_editor_session(template_id, session_id)` (your customer edits the template inside your product), `delete(template_id)` |
| `files` | `upload(params)`, `list(params)`, `delete(file_id)` |
| `suppressions` | `list(params)`, `create(params)`, `import(csv, params)` and `export_csv` ([a list as CSV](https://postilon.com/docs/suppressions#import-and-export-a-list)), `delete(suppression_id)` |
| `webhooks` | `create(params)`, `list(params)`, `get(webhook_id)`, `update(webhook_id, params)`, `delete(webhook_id)`, `test(webhook_id)`, `list_event_types`, `list_deliveries(params)`, `replay_delivery(delivery_id)`, `replay_failed(webhook_id)`, `rotate_secret(webhook_id, params)` ([change the signing secret](https://postilon.com/docs/webhooks#change-the-secret)), `verify_signature(raw_body, header, secret, tolerance:)` |
| `inbound` | `list(params)`, `get(inbound_id)`, `attachment(inbound_id, index)`, `raw(inbound_id)`, `forward(inbound_id, params, idempotency_key:)` |
| `forwarding_rules` | `create(params)`, `list`, `get(rule_id)`, `update(rule_id, params)`, `delete(rule_id)` |
| `streams` | `list`, `create(params)`, `get(name)`, `update(name, params)`, `delete(name)` |
| `inboxes` | `create(params)`, `list`, `get(inbox_id)`, `update(inbox_id, params)`, `delete(inbox_id)`, `send(inbox_id, params, idempotency_key:)`, `list_threads(inbox_id, params)`, `search_threads(inbox_id, params)`, `get_thread(inbox_id, thread_id)`, `update_thread(inbox_id, thread_id, params)`, `delete_thread(inbox_id, thread_id)`, `list_thread_emails(inbox_id, thread_id)`, `get_thread_email(inbox_id, thread_id, email_id)`, `reply(inbox_id, thread_id, email_id, params, idempotency_key:)`, `forward(inbox_id, thread_id, email_id, params, idempotency_key:)`, `create_draft(inbox_id, params)`, `list_drafts(inbox_id, params)`, `get_draft(inbox_id, draft_id)`, `update_draft(inbox_id, draft_id, params)`, `delete_draft(inbox_id, draft_id)`, `send_draft(inbox_id, draft_id, expected_updated_at:)`, `add_draft_attachment(inbox_id, draft_id, params)`, `delete_draft_attachment(inbox_id, draft_id, attachment_id)`, `add_thread_labels(inbox_id, thread_id, params)`, `set_thread_labels(inbox_id, thread_id, params)`, `remove_thread_label(inbox_id, thread_id, label_id)`, `list_labels(inbox_id)`, `create_label(inbox_id, params)`, `update_label(inbox_id, label_id, params)`, `delete_label(inbox_id, label_id)` |
| `contacts` | `create(params)`, `list(params)`, `export_csv`, `get(contact)`, `update(contact, params)`, `delete(contact)`, `list_segments(contact)`, `add_to_segment(contact, segment_id)`, `remove_from_segment(contact, segment_id)`, `list_topics(contact)`, `list_consents(contact, params)`, `update_topics(contact, params)`, `import(csv, params, filename:)`, `list_imports`, `get_import(import_id)` |
| `contact_properties` | `create(params)`, `list`, `get(property_id)`, `update(property_id, params)`, `delete(property_id)` |
| `segments` | `create(params)`, `list`, `get(segment_id)`, `preview(conditions)`, `update(segment_id, params)`, `delete(segment_id)`, `list_contacts(segment_id, params)` |
| `topics` | `create(params)`, `list`, `get(topic_id)`, `update(topic_id, params)`, `delete(topic_id)` |
| `forms` | `create(params)`, `list`, `get(form_id)`, `update(form_id, params)`, `delete(form_id)`, `list_submissions(form_id, params)` |
| `broadcasts` | `create(params)`, `list(params)`, `get(broadcast_id)`, `update(broadcast_id, params)`, `delete(broadcast_id)`, `send(broadcast_id, params)`, `cancel(broadcast_id)`, `choose_winner(broadcast_id, winner)`, `duplicate(broadcast_id)`, `test(broadcast_id, params)`, `list_recipients(broadcast_id, params)`, `export_recipients_csv(broadcast_id)` |
| `automations` | `create(params)`, `list(params)`, `get(automation_id)`, `update(automation_id, params)`, `delete(automation_id)`, `duplicate(automation_id)`, `activate(automation_id)`, `pause(automation_id)`, `test_step(automation_id, step_key, params)`, `list_runs(automation_id, params)`, `get_run(automation_id, run_id)`, `cancel_run(automation_id, run_id)`, `retry_run(automation_id, run_id)` |
| `events` | `send(params, idempotency_key:)`, `create(params)`, `list`, `get(event)`, `update(event, params)`, `delete(event)` |
| `analytics` | `get(params)` |
| `marketing` | `usage`, `get_settings`, `update_settings(params)` |
| `api_keys` | `create(params)`, `list(params)`, `pause(api_key_id)`, `resume(api_key_id)`, `revoke(api_key_id)`, `delete(api_key_id)` |
| `credits` | `get(params)`, `list_ledger(params)` |
| `workspaces` | `usage`, `list_audit_log(params)` (who changed what; needs a key with `audit_log: read`) |

`params` are the fields or filters of the [API reference](https://postilon.com/docs/api), as keywords or a hash.

Lists return `{ object: "list", data: […], count:, total:, has_more: }` and take `limit` (100 by default, at most 1000) and `offset`, newest first. A list method without `params` returns everything at once.

```ruby
offset = 0
loop do
  page = postilon.emails.list(status: "bounced", limit: 100, offset: offset)
  page[:data].each { |email| puts "#{email[:id]} #{email[:to].join(", ")}" }
  offset += page[:count]
  break unless page[:has_more]
end
```

## License

MIT, see [LICENSE](./LICENSE).
