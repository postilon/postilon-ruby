# frozen_string_literal: true

require_relative "fake_api"

class WebhookTest < Minitest::Test
  SECRET = "whsec_test_fixture_secret"
  BODY = '{"id":"evt_1","type":"email.delivered","data":{"email_id":"msg_1"}}'
  # Signed by the Postilon API server itself.
  SERVER_BODY = '{"id":"evt_2bC5dE8fG1hJ4kL7mN0p","type":"email.delivered","data":{"subject":"Grüße – 🎉"}}'
  SERVER_HEADER = "t=1761386403,v1=7aed1efef187a50bfc3f2cc7d81ec15fe66f294727a58336826aa6878d7b96f6"

  def sign(body, secret: SECRET, time: Time.now.to_i)
    "t=#{time},v1=#{OpenSSL::HMAC.hexdigest("SHA256", secret, "#{time}.#{body}")}"
  end

  def valid?(body, header, secret = SECRET, **options)
    Postilon::Webhook.verify_signature(body, header, secret, **options)
  end

  def test_accepts_the_servers_signature_within_the_tolerance
    assert valid?(SERVER_BODY, SERVER_HEADER, tolerance: 10**12)
    assert valid?(SERVER_BODY.b, SERVER_HEADER, tolerance: 10**12)
    refute valid?(SERVER_BODY, SERVER_HEADER)
  end

  def test_accepts_a_fresh_signature_also_through_the_client
    assert valid?(BODY, sign(BODY))
    assert Postilon::Client.new("ps_test_x").webhooks.verify_signature(BODY, sign(BODY), SECRET)
  end

  def test_rejects_another_body_or_secret
    refute valid?("#{BODY} ", sign(BODY))
    refute valid?(BODY, sign(BODY, secret: "whsec_other"))
    refute valid?(BODY, sign(BODY), "")
    refute valid?(BODY, sign(BODY), nil)
  end

  def test_rejects_timestamps_outside_the_tolerance
    now = Time.now.to_i
    refute valid?(BODY, sign(BODY, time: now - 310))
    refute valid?(BODY, sign(BODY, time: now + 310))
    assert valid?(BODY, sign(BODY, time: now - 290))
    refute valid?(BODY, sign(BODY, time: now - 290), tolerance: 60)
  end

  def test_malformed_headers_are_false
    t, v1 = sign(BODY).split(",")
    [nil, "", "garbage", "t", "v1", ",", t, v1, "t=,#{v1}", "t=abc,#{v1}", "t=-1,#{v1}", "#{t},v1=abcd", "#{t},#{v1}00",
     "#{t},v1=#{"z" * 64}", "#{t},#{v1.sub("v1", "v0")}"].each { |header| refute valid?(BODY, header), header.inspect }
  end

  def test_accepts_spaces_and_any_matching_signature
    t, v1 = sign(BODY).split(",")
    assert valid?(BODY, " #{t} , #{v1} ")
    assert valid?(BODY, "#{t},v1=#{"0" * 64},#{v1}")
    assert valid?(BODY, "#{t},v1=#{v1[3..-1].upcase}")
  end
end
