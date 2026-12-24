# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)

require "minitest/autorun"
require "postilon"
require "socket"

# A Postilon API on localhost that records each request and gives the answer the test sets.
class FakeAPI
  Call = Struct.new(:verb, :path, :headers, :body)

  attr_reader :calls, :url

  def initialize
    @calls = []
    @server = TCPServer.new("127.0.0.1", 0)
    @url = "http://127.0.0.1:#{@server.addr[1]}"
    answer(200, "{}")
    @thread = Thread.new { serve(@server.accept) while true }
    @thread.report_on_exception = false
  end

  def answer(status, body, headers = {})
    @response = [status, body, headers]
  end

  def close
    @thread.kill
    @server.close
  end

  private

  def serve(socket)
    verb, path, = socket.gets.split
    headers = {}
    while (line = socket.gets.chomp) != ""
      name, value = line.split(": ", 2)
      headers[name.downcase] = value
    end
    body = socket.read(headers["content-length"].to_i) if headers["content-length"]
    @calls << Call.new(verb, path, headers, body)

    status, content, extra = @response
    head = { "Content-Length" => content.bytesize, "Connection" => "close" }.merge(extra).map { |k, v| "#{k}: #{v}\r\n" }.join
    socket.write("HTTP/1.1 #{status} Status\r\n#{head}\r\n", content)
  ensure
    socket.close
  end
end

class APITest < Minitest::Test
  def setup
    @api = FakeAPI.new
    @client = Postilon::Client.new("ps_test_abc123", base_url: @api.url)
  end

  def teardown
    @api.close
  end
end
