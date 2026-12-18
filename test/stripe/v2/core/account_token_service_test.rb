# frozen_string_literal: true

require File.expand_path("../../../test_helper", __dir__)

module Stripe
  module V2
    module Core
      class AccountTokenServiceTest < Test::Unit::TestCase
        should "create and retrieve an account token" do
          stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens")
            .to_return(body: JSON.generate(
              object: "v2.core.account_token",
              id: "acctoken_123",
              used: false
            ))
          stub_request(:get, "#{Stripe::DEFAULT_API_BASE}/v2/core/account_tokens/acctoken_123")
            .to_return(body: JSON.generate(
              object: "v2.core.account_token",
              id: "acctoken_123",
              used: true
            ))

          client = Stripe::StripeClient.new("pk_test_123")
          token = client.v2.core.account_tokens.create(
            contact_email: "owner@example.com",
            display_name: "Example Account"
          )
          retrieved = client.v2.core.account_tokens.retrieve(token.id)

          assert_equal "acctoken_123", token.id
          assert_equal false, token.used
          assert_equal true, retrieved.used
        end

        should "pass an account token to account create and update requests" do
          stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts")
            .to_return(body: JSON.generate(
              object: "v2.core.account",
              id: "acct_123"
            ))
          stub_request(:post, "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts/acct_123")
            .to_return(body: JSON.generate(
              object: "v2.core.account",
              id: "acct_123"
            ))

          client = Stripe::StripeClient.new("sk_test_123")
          account = client.v2.core.accounts.create(account_token: "acctoken_123")
          client.v2.core.accounts.update(account.id, account_token: "acctoken_123")

          assert_requested(
            :post,
            "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts",
            body: hash_including(account_token: "acctoken_123")
          )
          assert_requested(
            :post,
            "#{Stripe::DEFAULT_API_BASE}/v2/core/accounts/acct_123",
            body: hash_including(account_token: "acctoken_123")
          )
        end
      end
    end
  end
end
