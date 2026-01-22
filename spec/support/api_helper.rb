# frozen_string_literal: true

# =============================================================================
# API HELPER
# =============================================================================
# Helper methods for API testing using HTTParty.
# Provides a clean interface for making HTTP requests and validating responses.
#
# Usage:
#   include Helpers::ApiHelper
#   response = api_get('/users')
#   expect_status(response, 200)
# =============================================================================

require 'httparty'
require 'json'

module Helpers
  module ApiHelper
    # Base URL for API requests (override in tests or set via environment)
    API_BASE_URL = ENV.fetch('API_BASE_URL', 'https://jsonplaceholder.typicode.com')

    # Default headers
    DEFAULT_HEADERS = {
      'Content-Type' => 'application/json',
      'Accept' => 'application/json'
    }.freeze

    # -------------------------------------------------------------------------
    # HTTP METHODS
    # -------------------------------------------------------------------------

    # GET request
    def api_get(endpoint, params: {}, headers: {})
      HTTParty.get(
        build_url(endpoint),
        query: params,
        headers: DEFAULT_HEADERS.merge(headers)
      )
    end

    # POST request
    def api_post(endpoint, body: {}, headers: {})
      HTTParty.post(
        build_url(endpoint),
        body: body.to_json,
        headers: DEFAULT_HEADERS.merge(headers)
      )
    end

    # PUT request
    def api_put(endpoint, body: {}, headers: {})
      HTTParty.put(
        build_url(endpoint),
        body: body.to_json,
        headers: DEFAULT_HEADERS.merge(headers)
      )
    end

    # PATCH request
    def api_patch(endpoint, body: {}, headers: {})
      HTTParty.patch(
        build_url(endpoint),
        body: body.to_json,
        headers: DEFAULT_HEADERS.merge(headers)
      )
    end

    # DELETE request
    def api_delete(endpoint, headers: {})
      HTTParty.delete(
        build_url(endpoint),
        headers: DEFAULT_HEADERS.merge(headers)
      )
    end

    # -------------------------------------------------------------------------
    # RESPONSE HELPERS
    # -------------------------------------------------------------------------

    # Get response body as hash
    def response_body(response)
      JSON.parse(response.body, symbolize_names: true)
    rescue JSON::ParserError
      response.body
    end

    # Get specific field from response
    def response_field(response, field)
      body = response_body(response)
      body.is_a?(Hash) ? body[field.to_sym] : nil
    end

    # -------------------------------------------------------------------------
    # ASSERTIONS
    # -------------------------------------------------------------------------

    # Assert response status code
    def expect_status(response, expected_code)
      expect(response.code).to eq(expected_code),
        "Expected status #{expected_code}, got #{response.code}. Body: #{response.body}"
    end

    # Assert response contains key
    def expect_response_key(response, key)
      body = response_body(response)
      expect(body).to have_key(key.to_sym),
        "Expected response to contain key '#{key}'. Body: #{body}"
    end

    # Assert response field value
    def expect_field_value(response, field, expected_value)
      actual = response_field(response, field)
      expect(actual).to eq(expected_value),
        "Expected '#{field}' to be '#{expected_value}', got '#{actual}'"
    end

    # Assert response is an array
    def expect_array_response(response)
      body = response_body(response)
      expect(body).to be_an(Array),
        "Expected array response, got #{body.class}"
    end

    # Assert array has items
    def expect_array_length(response, expected_length)
      body = response_body(response)
      expect(body.length).to eq(expected_length),
        "Expected #{expected_length} items, got #{body.length}"
    end

    # Assert response time within limit
    def expect_response_time(response, max_ms)
      # HTTParty doesn't track time, so we'd need to measure manually
      # This is a placeholder for the pattern
      true
    end

    # -------------------------------------------------------------------------
    # AUTHENTICATION HELPERS
    # -------------------------------------------------------------------------

    # Add bearer token to headers
    def with_auth_token(token)
      { 'Authorization' => "Bearer #{token}" }
    end

    # Add basic auth
    def with_basic_auth(username, password)
      encoded = Base64.strict_encode64("#{username}:#{password}")
      { 'Authorization' => "Basic #{encoded}" }
    end

    private

    # Build full URL from endpoint
    def build_url(endpoint)
      endpoint.start_with?('http') ? endpoint : "#{API_BASE_URL}#{endpoint}"
    end
  end
end
