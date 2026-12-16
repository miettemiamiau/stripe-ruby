# typed: ignore
# frozen_string_literal: true

require File.expand_path("../test_helper", __dir__)
require File.expand_path("../../app/account_token_app", __dir__)

module Stripe
  class AccountTokenAppTest < Test::Unit::TestCase
    setup do
      ENV["STRIPE_PUBLISHABLE_KEY"] = "pk_test_123"
      ENV["STRIPE_SECRET_KEY"] = "sk_test_123"
      ENV["STRIPE_API_VERSION"] = "2026-11-18.preview"
      ENV["SESSION_SECRET"] = "test_session_secret_0123456789abcdef0123456789abcdef0123456789abcdef"
      ENV["TOKEN_STATUS_RPC_URL"] = "http://127.0.0.1:8545"
      ENV["TOKEN_STATUS_CONTRACT_ADDRESS"] = "0x1234567890123456789012345678901234567890"
      ENV.delete("TOKEN_STATUS_FROM")
      ENV["APP_ENV"] = "development"
      @request = Rack::MockRequest.new(Stripe::AccountTokenApp)
    end

    should "serve the secure form" do
      response = @request.get("/")

      assert_equal 200, response.status
      assert_equal "DENY", response["X-Frame-Options"]
      assert_includes response["Content-Security-Policy"], "frame-ancestors 'none'"
    end

    should "create an account with a server-side account token" do
      csrf_response = @request.get("/api/csrf")
      cookie = csrf_response["Set-Cookie"].split(";").first
      csrf_token = JSON.parse(csrf_response.body).fetch("token")

      stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens")
        .to_return(body: JSON.generate(
          object: "v2.core.account_token",
          id: "acctoken_123",
          used: false
        ))
      stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts")
        .to_return(body: JSON.generate(
          object: "v2.core.account",
          id: "acct_123"
        ))
      stub_request(:get, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens/acctoken_123")
        .to_return(body: JSON.generate(
          object: "v2.core.account_token",
          id: "acctoken_123",
          used: true
        ))
      chain_requests = []
      stub_request(:post, "http://127.0.0.1:8545")
        .to_return do |request|
          rpc_request = JSON.parse(request.body)
          chain_requests << rpc_request
          result = case rpc_request.fetch("method")
                   when "eth_chainId"
                     "0x7a69"
                   when "eth_accounts"
                     ["0xaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"]
                   when "eth_sendTransaction"
                     "0x#{'b' * 64}"
                   when "eth_getTransactionReceipt"
                     { "status" => "0x1" }
                   end
          { status: 200, body: JSON.generate(jsonrpc: "2.0", id: rpc_request.fetch("id"), result: result) }
        end

      response = @request.post(
        "/api/accounts",
        "HTTP_COOKIE" => cookie,
        "HTTP_X_CSRF_TOKEN" => csrf_token,
        "CONTENT_TYPE" => "application/json",
        input: JSON.generate(
          display_name: "Example Account",
          contact_email: "owner@example.com",
          contact_phone: "+15555550100"
        )
      )

      assert_equal 201, response.status
      response_body = JSON.parse(response.body)
      assert_equal "acct_123", response_body.fetch("account_id")
      assert_equal true, response_body.fetch("account_token_used")
      assert_equal "0x#{'b' * 64}", response_body.fetch("blockchain_transaction_hash")
      assert_not_include response.body, "acctoken_123"
      assert_not_include response.body, "owner@example.com"
      transaction = chain_requests.find { |rpc| rpc["method"] == "eth_sendTransaction" }
      assert_equal 68, transaction.dig("params", 0, "data").length
      assert_not_include transaction.dig("params", 0, "data"), "acctoken_123"
      assert_requested(
        :post,
        "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts",
        body: hash_including(account_token: "acctoken_123")
      )
    end

    should "reject account creation without a valid CSRF token" do
      response = @request.post(
        "/api/accounts",
        "CONTENT_TYPE" => "application/json",
        input: JSON.generate(
          display_name: "Example Account",
          contact_email: "owner@example.com",
          contact_phone: "+15555550100"
        )
      )

      assert_equal 403, response.status
    end

    should "report the created Stripe account when the local chain rejects the status write" do
      csrf_response = @request.get("/api/csrf")
      cookie = csrf_response["Set-Cookie"].split(";").first
      csrf_token = JSON.parse(csrf_response.body).fetch("token")

      stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens")
        .to_return(body: JSON.generate(object: "v2.core.account_token", id: "acctoken_123", used: false))
      stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts")
        .to_return(body: JSON.generate(object: "v2.core.account", id: "acct_123"))
      stub_request(:get, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens/acctoken_123")
        .to_return(body: JSON.generate(object: "v2.core.account_token", id: "acctoken_123", used: true))
      stub_request(:post, "http://127.0.0.1:8545")
        .to_return(body: JSON.generate(jsonrpc: "2.0", id: 1, result: "0x1"))

      response = @request.post(
        "/api/accounts",
        "HTTP_COOKIE" => cookie,
        "HTTP_X_CSRF_TOKEN" => csrf_token,
        "CONTENT_TYPE" => "application/json",
        input: JSON.generate(
          display_name: "Example Account",
          contact_email: "owner@example.com",
          contact_phone: "+15555550100"
        )
      )

      assert_equal 502, response.status
      body = JSON.parse(response.body)
      assert_equal "acct_123", body.fetch("account_id")
      assert_equal false, body.fetch("blockchain_recorded")
      assert_match(/chain ID 31337/, body.fetch("error"))
    end

    should "require HTTPS in production" do
      ENV["APP_ENV"] = "production"

      response = @request.get("/")

      assert_equal 400, response.status
      assert_equal "HTTPS required", response.body
    end
  end
end
