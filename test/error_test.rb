# frozen_string_literal: true

require_relative "fake_api"

class ErrorTest < APITest
  def refused(status, body, headers = {})
    @api.answer(status, body, headers)
    assert_raises(Postilon::Error) { @client.emails.get("msg_1") }
  end

  def test_an_api_error_has_status_code_and_message
    error = refused(403, '{"error":{"code":"domain_not_verified","message":"Domain is not verified."}}', "X-RateLimit-Reset" => "1761386404")
    assert_equal [403, "domain_not_verified", "Domain is not verified.", nil], [error.status, error.code, error.message, error.rate_limit_reset]
  end

  def test_a_rate_limit_has_its_reset
    body = '{"error":{"code":"rate_limit_exceeded","message":"Slow down."}}'
    assert_equal 1_761_386_404, refused(429, body, "X-RateLimit-Reset" => "1761386404").rate_limit_reset
    assert_nil refused(429, body, "X-RateLimit-Reset" => "soon").rate_limit_reset
    assert_nil refused(429, body).rate_limit_reset
    assert_nil refused(429, '{"error":{"code":"daily_limit_reached","message":"x"}}', "X-RateLimit-Reset" => "1761386404").rate_limit_reset
  end

  def test_other_bodies_get_http_error
    ["<html>Bad gateway</html>", "", "[]", '{"error":"x"}'].each do |body|
      error = refused(502, body)
      assert_equal [502, "http_error", "HTTP 502"], [error.status, error.code, error.message]
    end
    assert_equal "HTTP 404", refused(404, '{"error":{"code":"not_found","message":""}}').message
  end

  def test_network_failures_are_not_wrapped
    @api.close
    assert_raises(Errno::ECONNREFUSED) { @client.emails.get("msg_1") }
  end

  def test_a_silent_server_times_out
    silent = TCPServer.new("127.0.0.1", 0)
    client = Postilon::Client.new("ps_test_x", base_url: "http://127.0.0.1:#{silent.addr[1]}", timeout: 0.1)
    assert_raises(Net::ReadTimeout) { client.emails.get("msg_1") }
  ensure
    silent.close
  end
end
