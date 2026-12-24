# frozen_string_literal: true

require "json"
require "net/http"
require "securerandom"
require "uri"

module Postilon
  # Client for the Postilon API. Fields have the API's own names, given as keywords or as a hash, and
  # every method returns the JSON response as a Hash with symbol keys. An error answered by the API
  # raises a Postilon::Error. One client can be shared between threads.
  #
  #   postilon = Postilon::Client.new(ENV.fetch("POSTILON_API_KEY"))
  #   postilon.emails.send(from: "hello@acme.com", to: "jane@example.com", subject: "Hi", text: "Hello")
  class Client
    DEFAULT_BASE_URL = "https://api.postilon.com"

    attr_reader :emails, :domains, :templates, :files, :suppressions, :webhooks, :inbound, :forwarding_rules,
                :streams, :inboxes, :contacts, :contact_properties, :segments, :topics, :forms,
                :broadcasts, :automations, :events, :analytics, :marketing, :api_keys, :credits,
                :workspaces

    # +api_key+ is a `ps_live_…` or `ps_test_…` key. +timeout+ is in seconds, for connecting and for
    # each wait on the network.
    def initialize(api_key, base_url: DEFAULT_BASE_URL, timeout: 30)
      raise ArgumentError, "Postilon: an API key is required (ps_live_… or ps_test_…)." if api_key.to_s.empty?

      @api_key = api_key
      @base_url = base_url.chomp("/")
      @timeout = timeout

      @emails = Resources::Emails.new(self)
      @domains = Resources::Domains.new(self)
      @templates = Resources::Templates.new(self)
      @files = Resources::Files.new(self)
      @suppressions = Resources::Suppressions.new(self)
      @webhooks = Resources::Webhooks.new(self)
      @inbound = Resources::Inbound.new(self)
      @forwarding_rules = Resources::ForwardingRules.new(self)
      @streams = Resources::Streams.new(self)
      @inboxes = Resources::Inboxes.new(self)
      @contacts = Resources::Contacts.new(self)
      @contact_properties = Resources::ContactProperties.new(self)
      @segments = Resources::Segments.new(self)
      @topics = Resources::Topics.new(self)
      @forms = Resources::Forms.new(self)
      @broadcasts = Resources::Broadcasts.new(self)
      @automations = Resources::Automations.new(self)
      @events = Resources::Events.new(self)
      @analytics = Resources::Analytics.new(self)
      @marketing = Resources::Marketing.new(self)
      @api_keys = Resources::ApiKeys.new(self)
      @credits = Resources::Credits.new(self)
      @workspaces = Resources::Workspaces.new(self)
    end

    # The API key stays out of logs and error pages.
    def inspect
      "#<#{self.class} #{@base_url}>"
    end

    # @private Returns the parsed JSON response, or with +raw+ the body as it came. A Hash or Array
    # +body+ is sent as JSON, a String as it is, with +content_type+. Nil values in +query+ are left out.
    def request(verb, path, query: {}, body: nil, idempotency_key: nil, batch_validation: nil, raw: false, content_type: "application/json")
      uri = URI(@base_url + path)
      query = query.compact
      uri.query = URI.encode_www_form(query) unless query.empty?

      http_request = Net::HTTP.const_get(verb.capitalize).new(uri)
      http_request["Authorization"] = "Bearer #{@api_key}"
      http_request["Accept"] = "application/json"
      http_request["User-Agent"] = "postilon-ruby/#{VERSION}"
      http_request["Idempotency-Key"] = idempotency_key unless idempotency_key.to_s.empty?
      http_request["X-Batch-Validation"] = batch_validation if batch_validation
      if http_request.request_body_permitted?
        # Without a body too: Net::HTTP would call an empty one a form.
        http_request["Content-Type"] = content_type
        http_request.body = body.is_a?(String) ? body : JSON.generate(body) if body
      end

      response = connection(uri).start { |http| http.request(http_request) }
      raise Error.from_response(response) unless response.is_a?(Net::HTTPSuccess)

      raw ? response.body : JSON.parse(response.body, symbolize_names: true)
    end

    private

    def connection(uri)
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = http.read_timeout = http.write_timeout = @timeout
      http.max_retries = 0 # Net::HTTP would repeat a DELETE by itself
      http
    end
  end
end
