# frozen_string_literal: true

require_relative "fake_api"

class ClientTest < APITest
  BATCH = { from: "a@acme.com", stream: "receipts", batch: [{ to: "b@example.com", variables: { n: "1", total: 19.9 } }] }.freeze
  AUTOMATION = { name: "Welcome", trigger: { type: "event", event_name: "user.signed_up" }, steps: [{ key: "wait", type: "delay", config: { duration: "1d" } }], status: "active" }.freeze
  BRANCHED = { steps: [{ key: "is_pro", type: "condition", config: { type: "rule", field: "event.plan", operator: "eq", value: "pro" }, branches: { condition_met: [{ key: "has_plan", type: "condition", config: { type: "rule", field: "contact.plan", operator: "exists" }, branches: { condition_met: [], condition_not_met: [] } }], condition_not_met: [{ key: "wait", type: "delay", config: { duration: "3 days" } }] } }] }.freeze
  BROADCAST = { name: "December news", from: "Acme <news@acme.com>", subject: "News", segment_id: "seg_1", html: "<a href=\"{{ unsubscribe_url }}\">Unsubscribe</a>", send: true, scheduled_at: "2026-12-24T09:00:00+07:00" }.freeze
  CONTACT = { email: "jane@example.com", first_name: "Jane", properties: { plan: "pro" }, segments: [{ id: "seg_1" }], topics: [{ id: "top_1", subscription: "opt_in" }] }.freeze
  CONTACT_STEPS = { steps: [{ key: "join", type: "add_to_segment", config: { segment_id: "seg_1" } }, { key: "mark", type: "contact_update", config: { first_name: "Ann", properties: { plan: "pro", trial_ends: nil } } }] }.freeze
  EXITS = { exit_events: [{ event_name: "order.paid" }] }.freeze
  IS_PRO = { type: "rule", field: "contact.properties.plan", operator: "eq", value: "pro" }.freeze
  KEY = { name: "Billing service", scope: "sending_access", environment: "live", expires_in_days: 90, domain_id: "dom_1", stream: "receipts" }.freeze
  MORE_STEPS = { steps: [{ key: "once", type: "skip_repeats", config: { skip: "for", duration: "7 days" } }, { key: "wait", type: "wait_for_event", config: { event_name: "order.paid", timeout: "1 day", filter_rule: { type: "rule", field: "event.order_id", operator: "eq", value: { var: "event.order_id" } } } }, { key: "save", type: "contact_update", config: { first_name: { var: "event.first_name" }, properties: { plan: { var: "event.plan" } } } }, { key: "stop", type: "topic_update", config: { topic_id: "top_1", subscription: "opt_out" } }, { key: "remove", type: "contact_delete", config: [] }] }.freeze
  TOPIC = { name: "Product news", description: "What we ship", default_subscription: "opt_in", visibility: "public" }.freeze

  # Every method: its request, and the call that makes it.
  REQUESTS = [
    ["POST", "/v1/emails/batch", BATCH, ->(c) { c.emails.send_batch(BATCH) }],
    ["GET", "/v1/emails/msg_1", nil, ->(c) { c.emails.get("msg_1") }],
    ["GET", "/v1/emails", nil, ->(c) { c.emails.list }],
    ["GET", "/v1/emails/events?after=evt_1&type=email.bounced", nil, ->(c) { c.emails.list_events(after: "evt_1", type: "email.bounced") }],
    ["PATCH", "/v1/emails/msg_1", { scheduled_at: "2026-11-02T09:00:00Z" }, ->(c) { c.emails.update("msg_1", scheduled_at: "2026-11-02T09:00:00Z") }],
    ["POST", "/v1/emails/msg_1/cancel", nil, ->(c) { c.emails.cancel("msg_1") }],
    ["POST", "/v1/domains", { domain_name: "acme.com" }, ->(c) { c.domains.create(domain_name: "acme.com") }],
    ["GET", "/v1/domains", nil, ->(c) { c.domains.list }],
    ["GET", "/v1/domains/dom_1", nil, ->(c) { c.domains.get("dom_1") }],
    ["POST", "/v1/domains/dom_1/verify", nil, ->(c) { c.domains.verify("dom_1") }],
    ["PATCH", "/v1/domains/dom_1", { open_tracking_enabled: false }, ->(c) { c.domains.update("dom_1", open_tracking_enabled: false) }],
    ["PATCH", "/v1/domains/dom_1", { inbound_domain: "reply.acme.com" }, ->(c) { c.domains.update("dom_1", inbound_domain: "reply.acme.com") }],
    ["DELETE", "/v1/domains/dom_1", nil, ->(c) { c.domains.delete("dom_1") }],
    ["POST", "/v1/emails/validate/batch", { emails: ["bob@acme.com"] }, ->(c) { c.emails.validate_batch(["bob@acme.com"]) }],
    ["POST", "/v1/emails/msg_1/share", nil, ->(c) { c.emails.share("msg_1") }],
    ["GET", "/v1/domains/dom_1/dmarc?days=7", nil, ->(c) { c.domains.get_dmarc_report("dom_1", days: 7) }],
    ["POST", "/v1/emails/validate", { email: "bob@acme.com" }, ->(c) { c.emails.validate("bob@acme.com") }],
    ["POST", "/v1/emails/check", { subject: "Hi", html: "<p/>" }, ->(c) { c.emails.check(subject: "Hi", html: "<p/>") }],
    ["POST", "/v1/templates", { name: "Welcome", subject_template: "Hi {{ name }}" }, ->(c) { c.templates.create(name: "Welcome", subject_template: "Hi {{ name }}") }],
    ["GET", "/v1/templates?limit=5", nil, ->(c) { c.templates.list(limit: 5) }],
    ["GET", "/v1/templates/tmpl_1", nil, ->(c) { c.templates.get("tmpl_1") }],
    ["PATCH", "/v1/templates/tmpl_1", { html_template: "<p/>" }, ->(c) { c.templates.update("tmpl_1", html_template: "<p/>") }],
    ["PATCH", "/v1/templates/tmpl_1", { variables: ["name", { key: "total", type: "number", fallback_value: 0 }] }, ->(c) { c.templates.update("tmpl_1", variables: ["name", { key: "total", type: "number", fallback_value: 0 }]) }],
    ["PATCH", "/v1/templates/tmpl_1", { layout_id: "tmpl_2" }, ->(c) { c.templates.update("tmpl_1", layout_id: "tmpl_2") }],
    ["POST", "/v1/templates/tmpl_1/publish", nil, ->(c) { c.templates.publish("tmpl_1") }],
    ["POST", "/v1/templates/tmpl_1/duplicate", nil, ->(c) { c.templates.duplicate("tmpl_1") }],
    ["GET", "/v1/templates/tmpl_1/versions?limit=5", nil, ->(c) { c.templates.list_versions("tmpl_1", limit: 5) }],
    ["GET", "/v1/templates/tmpl_1/versions/2", nil, ->(c) { c.templates.get_version("tmpl_1", 2) }],
    ["POST", "/v1/templates/tmpl_1/versions/2/restore", nil, ->(c) { c.templates.restore_version("tmpl_1", 2) }],
    ["DELETE", "/v1/templates/tmpl_1", nil, ->(c) { c.templates.delete("tmpl_1") }],
    ["POST", "/v1/templates/tmpl_1/editor-sessions", { origins: ["https://app.acme.com"], customer: "cus_1", expires_in: 3600 }, ->(c) { c.templates.create_editor_session("tmpl_1", origins: ["https://app.acme.com"], customer: "cus_1", expires_in: 3600) }],
    ["DELETE", "/v1/templates/tmpl_1/editor-sessions/edt_1", nil, ->(c) { c.templates.delete_editor_session("tmpl_1", "edt_1") }],
    ["POST", "/v1/files", { filename: "a.pdf", content_type: "application/pdf", content: "JVBERi0=" }, ->(c) { c.files.upload(filename: "a.pdf", content_type: "application/pdf", content: "JVBERi0=") }],
    ["GET", "/v1/files", nil, ->(c) { c.files.list }],
    ["DELETE", "/v1/files/file_1", nil, ->(c) { c.files.delete("file_1") }],
    ["GET", "/v1/suppressions?offset=100", nil, ->(c) { c.suppressions.list(offset: 100) }],
    ["POST", "/v1/suppressions", { email_address: "jane@example.com" }, ->(c) { c.suppressions.create(email_address: "jane@example.com") }],
    ["POST", "/v1/suppressions", { email_address: "jane@example.com", reason: "unsubscribe", stream: "newsletter" }, ->(c) { c.suppressions.create(email_address: "jane@example.com", reason: "unsubscribe", stream: "newsletter") }],
    ["GET", "/v1/suppressions?q=%40acme.com", nil, ->(c) { c.suppressions.list(q: "@acme.com") }],
    ["DELETE", "/v1/suppressions/sup_1", nil, ->(c) { c.suppressions.delete("sup_1") }],
    ["POST", "/v1/webhooks", { url: "https://acme.com/hook", subscribed_events: ["inbox.email.received", "*"] }, ->(c) { c.webhooks.create(url: "https://acme.com/hook", subscribed_events: ["inbox.email.received", "*"]) }],
    ["POST", "/v1/webhooks", { url: "https://acme.com/hook", subscribed_events: ["email.bounced"] }, ->(c) { c.webhooks.create(url: "https://acme.com/hook", subscribed_events: ["email.bounced"]) }],
    ["GET", "/v1/webhooks", nil, ->(c) { c.webhooks.list }],
    ["GET", "/v1/webhooks/wh_1", nil, ->(c) { c.webhooks.get("wh_1") }],
    ["PATCH", "/v1/webhooks/wh_1", { is_active: false }, ->(c) { c.webhooks.update("wh_1", is_active: false) }],
    ["DELETE", "/v1/webhooks/wh_1", nil, ->(c) { c.webhooks.delete("wh_1") }],
    ["POST", "/v1/webhooks/wh_1/test", nil, ->(c) { c.webhooks.test("wh_1") }],
    ["GET", "/v1/webhooks/events", nil, ->(c) { c.webhooks.list_event_types }],
    ["GET", "/v1/webhooks/deliveries?webhook_id=wh_1", nil, ->(c) { c.webhooks.list_deliveries(webhook_id: "wh_1") }],
    ["POST", "/v1/webhooks/wh_1/replay-failed", nil, ->(c) { c.webhooks.replay_failed("wh_1") }],
    ["POST", "/v1/webhooks/wh_1/rotate-secret", {}, ->(c) { c.webhooks.rotate_secret("wh_1") }],
    ["POST", "/v1/webhooks/wh_1/rotate-secret", { keep_old_hours: 0 }, ->(c) { c.webhooks.rotate_secret("wh_1", keep_old_hours: 0) }],
    ["POST", "/v1/emails/msg_1/resend", {}, ->(c) { c.emails.resend("msg_1") }],
    ["POST", "/v1/emails/msg_1/resend", { to: "jane@example.com" }, ->(c) { c.emails.resend("msg_1", to: "jane@example.com") }],
    ["POST", "/v1/webhooks/deliveries/whd_1/replay", nil, ->(c) { c.webhooks.replay_delivery("whd_1") }],
    ["GET", "/v1/streams", nil, ->(c) { c.streams.list }],
    ["POST", "/v1/streams", { name: "receipts", description: "Order receipts" }, ->(c) { c.streams.create(name: "receipts", description: "Order receipts") }],
    ["GET", "/v1/streams/receipts", nil, ->(c) { c.streams.get("receipts") }],
    ["PATCH", "/v1/streams/receipts", { description: "Receipts and invoices" }, ->(c) { c.streams.update("receipts", description: "Receipts and invoices") }],
    ["DELETE", "/v1/streams/receipts", nil, ->(c) { c.streams.delete("receipts") }],
    ["GET", "/v1/inbound?q=order&limit=10", nil, ->(c) { c.inbound.list(q: "order", limit: 10) }],
    ["POST", "/v1/inbound/inb_1/forward", { to: "jane@example.com" }, ->(c) { c.inbound.forward("inb_1", to: "jane@example.com") }],
    ["POST", "/v1/forwarding-rules", { recipient: "support@reply.acme.com", forward_to: ["team@acme.com"] }, ->(c) { c.forwarding_rules.create(recipient: "support@reply.acme.com", forward_to: ["team@acme.com"]) }],
    ["GET", "/v1/forwarding-rules", nil, ->(c) { c.forwarding_rules.list }],
    ["GET", "/v1/forwarding-rules/fwd_1", nil, ->(c) { c.forwarding_rules.get("fwd_1") }],
    ["PATCH", "/v1/forwarding-rules/fwd_1", { enabled: false }, ->(c) { c.forwarding_rules.update("fwd_1", enabled: false) }],
    ["DELETE", "/v1/forwarding-rules/fwd_1", nil, ->(c) { c.forwarding_rules.delete("fwd_1") }],
    ["GET", "/v1/inbound/inb_1", nil, ->(c) { c.inbound.get("inb_1") }],
    ["GET", "/v1/domains/dom_1/connect-link", nil, ->(c) { c.domains.get_connect_link("dom_1") }],
    ["GET", "/v1/domains/dom_1/tracking", nil, ->(c) { c.domains.get_tracking("dom_1") }],
    ["PUT", "/v1/domains/dom_1/tracking", { subdomain: "links" }, ->(c) { c.domains.set_tracking("dom_1", subdomain: "links") }],
    ["POST", "/v1/domains/dom_1/tracking/verify", nil, ->(c) { c.domains.verify_tracking("dom_1") }],
    ["DELETE", "/v1/domains/dom_1/tracking", nil, ->(c) { c.domains.delete_tracking("dom_1") }],
    ["GET", "/v1/analytics?from=2026-12-01&to=2026-12-07&tz=Asia%2FJakarta&stream=receipts&domain=acme.com", nil, ->(c) { c.analytics.get(from: "2026-12-01", to: "2026-12-07", tz: "Asia/Jakarta", stream: "receipts", domain: "acme.com") }],
    ["GET", "/v1/analytics?days=7", nil, ->(c) { c.analytics.get(days: 7) }],
    ["POST", "/v1/contacts", CONTACT, ->(c) { c.contacts.create(CONTACT) }],
    ["GET", "/v1/contacts?q=jane&segment_id=seg_1&limit=10", nil, ->(c) { c.contacts.list(q: "jane", segment_id: "seg_1", limit: 10) }],
    ["GET", "/v1/contacts/jane%40example.com", nil, ->(c) { c.contacts.get("jane@example.com") }],
    ["GET", "/v1/contacts/con_1", nil, ->(c) { c.contacts.get("con_1") }],
    ["PATCH", "/v1/contacts/con_1", { properties: { plan: nil } }, ->(c) { c.contacts.update("con_1", properties: { plan: nil }) }],
    ["DELETE", "/v1/contacts/jane%40example.com", nil, ->(c) { c.contacts.delete("jane@example.com") }],
    ["GET", "/v1/contacts/con_1/segments", nil, ->(c) { c.contacts.list_segments("con_1") }],
    ["POST", "/v1/contacts/con_1/segments/seg_1", nil, ->(c) { c.contacts.add_to_segment("con_1", "seg_1") }],
    ["DELETE", "/v1/contacts/con_1/segments/seg_1", nil, ->(c) { c.contacts.remove_from_segment("con_1", "seg_1") }],
    ["GET", "/v1/contacts/con_1/topics", nil, ->(c) { c.contacts.list_topics("con_1") }],
    ["GET", "/v1/contacts/con_1/consents?limit=5", nil, ->(c) { c.contacts.list_consents("con_1", limit: 5) }],
    ["PATCH", "/v1/contacts/con_1/topics", { topics: [{ id: "top_1", subscription: "opt_out" }] }, ->(c) { c.contacts.update_topics("con_1", topics: [{ id: "top_1", subscription: "opt_out" }]) }],
    ["GET", "/v1/contacts/imports", nil, ->(c) { c.contacts.list_imports }],
    ["GET", "/v1/contacts/imports/imp_1", nil, ->(c) { c.contacts.get_import("imp_1") }],
    ["POST", "/v1/contact-properties", { key: "plan", type: "string", fallback_value: "free" }, ->(c) { c.contact_properties.create(key: "plan", type: "string", fallback_value: "free") }],
    ["GET", "/v1/contact-properties", nil, ->(c) { c.contact_properties.list }],
    ["GET", "/v1/contact-properties/prop_1", nil, ->(c) { c.contact_properties.get("prop_1") }],
    ["PATCH", "/v1/contact-properties/prop_1", { fallback_value: "starter" }, ->(c) { c.contact_properties.update("prop_1", fallback_value: "starter") }],
    ["DELETE", "/v1/contact-properties/prop_1", nil, ->(c) { c.contact_properties.delete("prop_1") }],
    ["POST", "/v1/segments/preview", { conditions: IS_PRO }, ->(c) { c.segments.preview(IS_PRO) }],
    ["POST", "/v1/segments", { name: "Customers" }, ->(c) { c.segments.create(name: "Customers") }],
    ["GET", "/v1/segments", nil, ->(c) { c.segments.list }],
    ["GET", "/v1/segments/seg_1", nil, ->(c) { c.segments.get("seg_1") }],
    ["PATCH", "/v1/segments/seg_1", { name: "Paying customers" }, ->(c) { c.segments.update("seg_1", name: "Paying customers") }],
    ["DELETE", "/v1/segments/seg_1", nil, ->(c) { c.segments.delete("seg_1") }],
    ["GET", "/v1/segments/seg_1/contacts?offset=100", nil, ->(c) { c.segments.list_contacts("seg_1", offset: 100) }],
    ["POST", "/v1/topics", TOPIC, ->(c) { c.topics.create(TOPIC) }],
    ["GET", "/v1/topics", nil, ->(c) { c.topics.list }],
    ["GET", "/v1/topics/top_1", nil, ->(c) { c.topics.get("top_1") }],
    ["PATCH", "/v1/topics/top_1", { visibility: "private" }, ->(c) { c.topics.update("top_1", visibility: "private") }],
    ["POST", "/v1/forms", { name: "Newsletter", segment_ids: ["seg_1"] }, ->(c) { c.forms.create(name: "Newsletter", segment_ids: ["seg_1"]) }],
    ["GET", "/v1/forms", nil, ->(c) { c.forms.list }],
    ["GET", "/v1/forms/frm_1", nil, ->(c) { c.forms.get("frm_1") }],
    ["PATCH", "/v1/forms/frm_1", { status: "paused" }, ->(c) { c.forms.update("frm_1", status: "paused") }],
    ["DELETE", "/v1/forms/frm_1", nil, ->(c) { c.forms.delete("frm_1") }],
    ["GET", "/v1/forms/frm_1/submissions?status=pending", nil, ->(c) { c.forms.list_submissions("frm_1", status: "pending") }],
    ["DELETE", "/v1/topics/top_1", nil, ->(c) { c.topics.delete("top_1") }],
    ["GET", "/v1/marketing/usage", nil, ->(c) { c.marketing.usage }],
    ["GET", "/v1/marketing/settings", nil, ->(c) { c.marketing.get_settings }],
    ["PUT", "/v1/marketing/settings", { postal_address: "Jl. Sudirman 1, Jakarta" }, ->(c) { c.marketing.update_settings(postal_address: "Jl. Sudirman 1, Jakarta") }],
    ["POST", "/v1/broadcasts", BROADCAST, ->(c) { c.broadcasts.create(BROADCAST) }],
    ["GET", "/v1/broadcasts?limit=20", nil, ->(c) { c.broadcasts.list(limit: 20) }],
    ["GET", "/v1/broadcasts/bc_1", nil, ->(c) { c.broadcasts.get("bc_1") }],
    ["PATCH", "/v1/broadcasts/bc_1", { subject: "Our news" }, ->(c) { c.broadcasts.update("bc_1", subject: "Our news") }],
    ["DELETE", "/v1/broadcasts/bc_1", nil, ->(c) { c.broadcasts.delete("bc_1") }],
    ["POST", "/v1/broadcasts/bc_1/send", nil, ->(c) { c.broadcasts.send("bc_1") }],
    ["POST", "/v1/broadcasts/bc_1/send", { scheduled_at: "2026-12-24T09:00:00+07:00" }, ->(c) { c.broadcasts.send("bc_1", scheduled_at: "2026-12-24T09:00:00+07:00") }],
    ["POST", "/v1/broadcasts/bc_1/cancel", nil, ->(c) { c.broadcasts.cancel("bc_1") }],
    ["POST", "/v1/broadcasts/bc_1/winner", { winner: "b" }, ->(c) { c.broadcasts.choose_winner("bc_1", "b") }],
    ["POST", "/v1/broadcasts/bc_1/duplicate", nil, ->(c) { c.broadcasts.duplicate("bc_1") }],
    ["POST", "/v1/broadcasts/bc_1/test", { to: ["you@acme.com"] }, ->(c) { c.broadcasts.test("bc_1", to: ["you@acme.com"]) }],
    ["GET", "/v1/broadcasts/bc_1/recipients?status=bounced", nil, ->(c) { c.broadcasts.list_recipients("bc_1", status: "bounced") }],
    ["POST", "/v1/automations", AUTOMATION, ->(c) { c.automations.create(AUTOMATION) }],
    ["GET", "/v1/automations?status=active", nil, ->(c) { c.automations.list(status: "active") }],
    ["GET", "/v1/automations/aut_1", nil, ->(c) { c.automations.get("aut_1") }],
    ["PATCH", "/v1/automations/aut_1", { name: "Onboarding" }, ->(c) { c.automations.update("aut_1", name: "Onboarding") }],
    ["DELETE", "/v1/automations/aut_1", nil, ->(c) { c.automations.delete("aut_1") }],
    ["POST", "/v1/automations/aut_1/duplicate", nil, ->(c) { c.automations.duplicate("aut_1") }],
    ["POST", "/v1/automations/aut_1/activate", nil, ->(c) { c.automations.activate("aut_1") }],
    ["POST", "/v1/automations/aut_1/pause", nil, ->(c) { c.automations.pause("aut_1") }],
    ["POST", "/v1/automations/aut_1/steps/upgrade/test", { to: ["you@acme.com"], payload: { plan: "free" } }, ->(c) { c.automations.test_step("aut_1", "upgrade", to: ["you@acme.com"], payload: { plan: "free" }) }],
    ["PATCH", "/v1/automations/aut_1", BRANCHED, ->(c) { c.automations.update("aut_1", BRANCHED) }],
    ["PATCH", "/v1/automations/aut_1", EXITS, ->(c) { c.automations.update("aut_1", EXITS) }],
    ["PATCH", "/v1/automations/aut_1", CONTACT_STEPS, ->(c) { c.automations.update("aut_1", CONTACT_STEPS) }],
    ["PATCH", "/v1/automations/aut_1", MORE_STEPS, ->(c) { c.automations.update("aut_1", MORE_STEPS) }],
    ["GET", "/v1/automations/aut_1/runs?status=running%2Cfailed", nil, ->(c) { c.automations.list_runs("aut_1", status: "running,failed") }],
    ["GET", "/v1/automations/aut_1/runs/run_1", nil, ->(c) { c.automations.get_run("aut_1", "run_1") }],
    ["POST", "/v1/automations/aut_1/runs/run_1/cancel", nil, ->(c) { c.automations.cancel_run("aut_1", "run_1") }],
    ["POST", "/v1/automations/aut_1/runs/run_1/retry", nil, ->(c) { c.automations.retry_run("aut_1", "run_1") }],
    ["POST", "/v1/events/send", { event: "user.signed_up", email: "jane@example.com", payload: { plan: "pro" } }, ->(c) { c.events.send(event: "user.signed_up", email: "jane@example.com", payload: { plan: "pro" }) }],
    ["POST", "/v1/events", { name: "user.signed_up", schema: { plan: "string" } }, ->(c) { c.events.create(name: "user.signed_up", schema: { plan: "string" }) }],
    ["GET", "/v1/events", nil, ->(c) { c.events.list }],
    ["GET", "/v1/events/user.signed_up", nil, ->(c) { c.events.get("user.signed_up") }],
    ["PATCH", "/v1/events/evt_1", { schema: { plan: "string", seats: "number" } }, ->(c) { c.events.update("evt_1", schema: { plan: "string", seats: "number" }) }],
    ["DELETE", "/v1/events/evt_1", nil, ->(c) { c.events.delete("evt_1") }],
    ["POST", "/v1/inboxes", { email_address: "support@reply.acme.com", name: "Support", from_name: "Acme Support" }, ->(c) { c.inboxes.create(email_address: "support@reply.acme.com", name: "Support", from_name: "Acme Support") }],
    ["GET", "/v1/inboxes", nil, ->(c) { c.inboxes.list }],
    ["GET", "/v1/inboxes/support%40reply.acme.com", nil, ->(c) { c.inboxes.get("support@reply.acme.com") }],
    ["PATCH", "/v1/inboxes/ibx_1", { from_name: "" }, ->(c) { c.inboxes.update("ibx_1", from_name: "") }],
    ["DELETE", "/v1/inboxes/ibx_1", nil, ->(c) { c.inboxes.delete("ibx_1") }],
    ["POST", "/v1/inboxes/ibx_1/emails", { to: ["jane@example.com"], subject: "Hello", text: "Hi" }, ->(c) { c.inboxes.send("ibx_1", to: ["jane@example.com"], subject: "Hello", text: "Hi") }],
    ["GET", "/v1/inboxes/ibx_1/threads?folders=inbox%2Carchive&labels=lbl_1%2Clbl_2&read=false&q=invoice&limit=20", nil, ->(c) { c.inboxes.list_threads("ibx_1", folders: "inbox,archive", labels: "lbl_1,lbl_2", read: false, q: "invoice", limit: 20) }],
    ["GET", "/v1/inboxes/ibx_1/threads/search?query=refund&read=true", nil, ->(c) { c.inboxes.search_threads("ibx_1", query: "refund", read: "true") }],
    ["GET", "/v1/inboxes/ibx_1/threads/thr_1", nil, ->(c) { c.inboxes.get_thread("ibx_1", "thr_1") }],
    ["PATCH", "/v1/inboxes/ibx_1/threads/thr_1", { folder: "archive", read: true }, ->(c) { c.inboxes.update_thread("ibx_1", "thr_1", folder: "archive", read: true) }],
    ["DELETE", "/v1/inboxes/ibx_1/threads/thr_1", nil, ->(c) { c.inboxes.delete_thread("ibx_1", "thr_1") }],
    ["GET", "/v1/inboxes/ibx_1/threads/thr_1/emails", nil, ->(c) { c.inboxes.list_thread_emails("ibx_1", "thr_1") }],
    ["GET", "/v1/inboxes/ibx_1/threads/thr_1/emails/inb_1", nil, ->(c) { c.inboxes.get_thread_email("ibx_1", "thr_1", "inb_1") }],
    ["POST", "/v1/inboxes/ibx_1/threads/thr_1/emails/inb_1/reply", { text: "Thanks", reply_all: true }, ->(c) { c.inboxes.reply("ibx_1", "thr_1", "inb_1", text: "Thanks", reply_all: true) }],
    ["PATCH", "/v1/inboxes/ibx_1/threads/thr_1", { assignee_email: nil }, ->(c) { c.inboxes.update_thread("ibx_1", "thr_1", assignee_email: nil) }],
    ["POST", "/v1/inboxes/ibx_1/threads/thr_1/emails/inb_1/forward", { to: "finance@acme.com", text: "FYI" }, ->(c) { c.inboxes.forward("ibx_1", "thr_1", "inb_1", to: "finance@acme.com", text: "FYI") }],
    ["POST", "/v1/inboxes/ibx_1/drafts", { thread_id: "thr_1", reply_to_email_id: "inb_1", text: "On it." }, ->(c) { c.inboxes.create_draft("ibx_1", thread_id: "thr_1", reply_to_email_id: "inb_1", text: "On it.") }],
    ["GET", "/v1/inboxes/ibx_1/drafts?thread_id=thr_1&limit=10", nil, ->(c) { c.inboxes.list_drafts("ibx_1", thread_id: "thr_1", limit: 10) }],
    ["GET", "/v1/inboxes/ibx_1/drafts/drf_1", nil, ->(c) { c.inboxes.get_draft("ibx_1", "drf_1") }],
    ["PATCH", "/v1/inboxes/ibx_1/drafts/drf_1", { subject: "Refund" }, ->(c) { c.inboxes.update_draft("ibx_1", "drf_1", subject: "Refund") }],
    ["DELETE", "/v1/inboxes/ibx_1/drafts/drf_1", nil, ->(c) { c.inboxes.delete_draft("ibx_1", "drf_1") }],
    ["POST", "/v1/inboxes/ibx_1/drafts/drf_1/send", { expected_updated_at: "2026-12-23T08:00:00Z" }, ->(c) { c.inboxes.send_draft("ibx_1", "drf_1", expected_updated_at: "2026-12-23T08:00:00Z") }],
    ["POST", "/v1/inboxes/ibx_1/drafts/drf_1/attachments", { filename: "a.txt", content: "aGk=" }, ->(c) { c.inboxes.add_draft_attachment("ibx_1", "drf_1", filename: "a.txt", content: "aGk=") }],
    ["DELETE", "/v1/inboxes/ibx_1/drafts/drf_1/attachments/att_1", nil, ->(c) { c.inboxes.delete_draft_attachment("ibx_1", "drf_1", "att_1") }],
    ["POST", "/v1/inboxes/ibx_1/drafts/drf_1/send", nil, ->(c) { c.inboxes.send_draft("ibx_1", "drf_1") }],
    ["POST", "/v1/inboxes/ibx_1/threads/thr_1/labels", { labels: ["lbl_1"] }, ->(c) { c.inboxes.add_thread_labels("ibx_1", "thr_1", labels: ["lbl_1"]) }],
    ["PUT", "/v1/inboxes/ibx_1/threads/thr_1/labels", { labels: [] }, ->(c) { c.inboxes.set_thread_labels("ibx_1", "thr_1", labels: []) }],
    ["DELETE", "/v1/inboxes/ibx_1/threads/thr_1/labels/lbl_1", nil, ->(c) { c.inboxes.remove_thread_label("ibx_1", "thr_1", "lbl_1") }],
    ["GET", "/v1/inboxes/ibx_1/labels", nil, ->(c) { c.inboxes.list_labels("ibx_1") }],
    ["POST", "/v1/inboxes/ibx_1/labels", { name: "Billing", color: "#2563EB" }, ->(c) { c.inboxes.create_label("ibx_1", name: "Billing", color: "#2563EB") }],
    ["PATCH", "/v1/inboxes/ibx_1/labels/lbl_1", { name: "Invoices" }, ->(c) { c.inboxes.update_label("ibx_1", "lbl_1", name: "Invoices") }],
    ["DELETE", "/v1/inboxes/ibx_1/labels/lbl_1", nil, ->(c) { c.inboxes.delete_label("ibx_1", "lbl_1") }],
    ["POST", "/v1/api-keys", KEY, ->(c) { c.api_keys.create(KEY) }],
    ["GET", "/v1/api-keys?limit=10", nil, ->(c) { c.api_keys.list(limit: 10) }],
    ["POST", "/v1/api-keys/key_1/pause", nil, ->(c) { c.api_keys.pause("key_1") }],
    ["POST", "/v1/api-keys/key_1/resume", nil, ->(c) { c.api_keys.resume("key_1") }],
    ["POST", "/v1/api-keys/key_1/revoke", nil, ->(c) { c.api_keys.revoke("key_1") }],
    ["DELETE", "/v1/api-keys/key_1", nil, ->(c) { c.api_keys.delete("key_1") }],
    ["GET", "/v1/credits", nil, ->(c) { c.credits.get }],
    ["GET", "/v1/credits?tz=Asia%2FJakarta", nil, ->(c) { c.credits.get(tz: "Asia/Jakarta") }],
    ["GET", "/v1/credits/ledger?limit=50&offset=50", nil, ->(c) { c.credits.list_ledger(limit: 50, offset: 50) }],
    ["GET", "/v1/workspaces/usage", nil, ->(c) { c.workspaces.usage }],
    ["GET", "/v1/workspaces/audit-log?type=account&limit=50", nil, ->(c) { c.workspaces.list_audit_log(type: "account", limit: 50) }],
  ].freeze

  def test_every_method_makes_its_request
    @api.answer(200, '{"object":"x"}')
    REQUESTS.each do |verb, path, body, call|
      result = call.call(@client)
      assert_equal({ object: "x" }, result) if result.is_a?(Hash)
      request = @api.calls.last
      sent = JSON.parse(request.body, symbolize_names: true) unless request.body.to_s.empty?
      assert_equal [verb, path, body], [request.verb, request.path, sent]
    end
    assert_equal REQUESTS.size, @api.calls.size
  end

  def test_every_resource_method_is_in_the_table
    source = File.read(__FILE__, encoding: "UTF-8")
    missing = Postilon::Client.instance_methods(false).flat_map do |name|
      resource = @client.public_send(name) if @client.method(name).arity.zero? && name != :inspect
      next [] if resource.nil?

      resource.class.instance_methods(false).map { |m| "#{name}.#{m}" }
    end
    missing.delete("webhooks.verify_signature") # in webhook_test.rb
    missing.reject! { |method| source.match?(/(@client|c)\.#{Regexp.escape(method)}\b/) }
    assert_empty missing
  end

  def test_send_makes_a_json_request
    @api.answer(202, '{"id":"msg_1","status":"queued"}')
    email = @client.emails.send(from: "Acme <a@acme.com>", to: "b@example.com", subject: "Grüße 🎉", text: "Hi", idempotency_key: "order-1")

    assert_equal({ id: "msg_1", status: "queued" }, email)
    call = @api.calls.last
    assert_equal ["POST", "/v1/emails"], [call.verb, call.path]
    assert_equal "Bearer ps_test_abc123", call.headers["authorization"]
    assert_equal "application/json", call.headers["content-type"]
    assert_equal "postilon-ruby/#{Postilon::VERSION}", call.headers["user-agent"]
    assert_equal "order-1", call.headers["idempotency-key"]
    assert_equal({ "from" => "Acme <a@acme.com>", "to" => "b@example.com", "subject" => "Grüße 🎉", "text" => "Hi" }, JSON.parse(call.body))
  end

  def test_fields_can_be_a_hash_with_symbol_or_string_keys
    symbols = { from: "a@acme.com", to: "b@example.com" }
    strings = { "from" => "a@acme.com", "to" => "b@example.com" }
    @client.emails.send(symbols, idempotency_key: "k")
    @client.emails.send(strings, idempotency_key: "k")
    @client.emails.send(strings, subject: "Hi")

    assert_equal [strings, strings, strings.merge("subject" => "Hi")], @api.calls.map { |c| JSON.parse(c.body) }
    assert_equal ["k", "k", nil], @api.calls.map { |c| c.headers["idempotency-key"] }
  end

  def test_send_batch_takes_a_list_and_a_validation_mode
    emails = [{ from: "a@acme.com", to: "b@example.com" }, { from: "a@acme.com", to: "c@example.com" }]
    @client.emails.send_batch(emails, idempotency_key: "batch-1", batch_validation: "permissive")

    call = @api.calls.last
    assert_equal emails, JSON.parse(call.body, symbolize_names: true)
    assert_equal ["batch-1", "permissive"], call.headers.values_at("idempotency-key", "x-batch-validation")
  end

  def test_get_has_no_body_and_leaves_nil_out_of_the_query
    @client.emails.list(status: "bounced", q: "jane doe", stream: nil, limit: 50)

    call = @api.calls.last
    assert_equal "/v1/emails?status=bounced&q=jane+doe&limit=50", call.path
    assert_nil call.body
    refute call.headers.key?("content-type")
  end

  def test_a_post_without_fields_says_its_body_is_empty
    @client.emails.cancel("msg_1")
    assert_equal "0", @api.calls.last.headers["content-length"]
  end

  def test_ids_are_escaped_and_required
    @client.contacts.get("jane+a/b@example.com")
    assert_equal "/v1/contacts/jane%2Ba%2Fb%40example.com", @api.calls.last.path

    assert_raises(ArgumentError) { @client.contacts.delete(nil) }
    assert_raises(ArgumentError) { @client.contacts.delete("") }
    assert_equal 1, @api.calls.size
  end

  def test_text_and_bytes_come_as_they_are
    csv = "id,subject\nmsg_1,Grüße\n"
    @api.answer(200, csv, "Content-Type" => "text/csv")
    assert_equal csv, @client.emails.export_csv(status: "bounced")
    assert_equal "/v1/emails/export.csv?status=bounced", @api.calls.last.path
    assert_equal csv, @client.contacts.export_csv
    assert_equal csv, @client.broadcasts.export_recipients_csv("bc_1")
    assert_equal "/v1/broadcasts/bc_1/recipients/export.csv", @api.calls.last.path
    assert_equal csv, @client.domains.get_zone_file("dom_1")
    assert_equal "/v1/domains/dom_1/zone-file", @api.calls.last.path

    bytes = "\x00\xFF%PDF".b
    @api.answer(200, bytes, "Content-Type" => "application/pdf")
    assert_equal bytes, @client.inbound.attachment("inb_1", 0)
    assert_equal "/v1/inbound/inb_1/attachments/0", @api.calls.last.path
    assert_equal bytes, @client.inbound.raw("inb_1")
    assert_equal "/v1/inbound/inb_1/raw", @api.calls.last.path
  end

  def test_import_sends_the_csv_as_a_file
    csv = "Email,First name\njané@example.com,Jané\n"
    @client.contacts.import(csv, column_map: { email: "Email" }, on_conflict: "skip", segments: nil, filename: %(a"b\n.csv))

    call = @api.calls.last
    boundary = call.headers["content-type"][/\Amultipart\/form-data; boundary=(.+)\z/, 1]
    expected = "--#{boundary}\r\nContent-Disposition: form-data; name=\"column_map\"\r\n\r\n{\"email\":\"Email\"}\r\n" \
               "--#{boundary}\r\nContent-Disposition: form-data; name=\"on_conflict\"\r\n\r\nskip\r\n" \
               "--#{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a\\\"b .csv\"\r\nContent-Type: text/csv\r\n\r\n#{csv}\r\n--#{boundary}--\r\n"
    assert_equal ["POST", "/v1/contacts/imports", expected.b], [call.verb, call.path, call.body]
  end

  def test_suppressions_as_csv
    @client.suppressions.import("email\njane@example.com\n", reason: "hard_bounce")
    call = @api.calls.last
    assert_equal ["POST", "/v1/suppressions/import"], [call.verb, call.path]
    assert_includes call.body, "name=\"reason\"\r\n\r\nhard_bounce\r\n"
    assert_includes call.body, "filename=\"suppressions.csv\"\r\nContent-Type: text/csv\r\n\r\nemail\njane@example.com\n\r\n"

    @api.answer(200, "email,reason,stream,created_at\n", "Content-Type" => "text/csv")
    assert_equal "email,reason,stream,created_at\n", @client.suppressions.export_csv
    assert_equal "/v1/suppressions/export.csv", @api.calls.last.path
  end

  def test_the_key_is_required_and_hidden
    assert_raises(ArgumentError) { Postilon::Client.new("") }
    assert_raises(ArgumentError) { Postilon::Client.new(nil) }
    refute_includes @client.inspect, "ps_test_abc123"
    refute_includes @client.emails.inspect, "ps_test_abc123"
  end
end
