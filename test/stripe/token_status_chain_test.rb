# typed: ignore
# frozen_string_literal: true

require File.expand_path("../test_helper", __dir__)
require File.expand_path("../../app/token_status_chain", __dir__)

module Stripe
  class TokenStatusChainTest < Test::Unit::TestCase
    setup do
      ENV["TOKEN_STATUS_RPC_URL"] = "http://127.0.0.1:8545"
      ENV["TOKEN_STATUS_CONTRACT_ADDRESS"] = "0x1234567890123456789012345678901234567890"
      ENV.delete("TOKEN_STATUS_FROM")
    end

    should "refuse RPC endpoints outside loopback" do
      ENV["TOKEN_STATUS_RPC_URL"] = "http://example.com:8545"

      error = assert_raises(TokenStatusChain::Error) { TokenStatusChain.new }

      assert_match(/loopback/, error.message)
    end

    should "refuse a chain that is not the local Anvil chain" do
      stub_request(:post, "http://127.0.0.1:8545")
        .to_return(body: JSON.generate(jsonrpc: "2.0", id: 1, result: "0x1"))

      error = assert_raises(TokenStatusChain::Error) do
        TokenStatusChain.new.publish("a" * 64, used: true)
      end

      assert_match(/chain ID 31337/, error.message)
    end
  end
end
