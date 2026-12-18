# typed: ignore
# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module Stripe
  class TokenStatusChain
    CHAIN_ID = "0x7a69"
    LOOPBACK_HOSTS = %w[localhost 127.0.0.1 ::1].freeze

    class Error < StandardError; end

    def initialize
      @uri = URI(ENV.fetch("TOKEN_STATUS_RPC_URL", "http://127.0.0.1:8545"))
      @contract_address = ENV.fetch("TOKEN_STATUS_CONTRACT_ADDRESS")
      validate_configuration
      @request_id = 0
    rescue KeyError => e
      raise Error, "Missing token-status chain configuration: #{e.key}"
    rescue URI::InvalidURIError
      raise Error, "Invalid token-status RPC URL"
    end

    def publish(record_id, used:)
      ensure_local_chain
      sender = ENV["TOKEN_STATUS_FROM"] || local_accounts.first
      raise Error, "No unlocked account available on the local chain" unless sender
      raise Error, "Invalid token-status sender address" unless sender.match?(/\A0x[0-9a-fA-F]{40}\z/)

      transaction_hash = rpc(
        "eth_sendTransaction",
        [{
          from: sender,
          to: @contract_address,
          value: "0x0",
          data: "0x#{record_id}#{used ? '01' : '00'}",
        }]
      )
      raise Error, "Local chain returned an invalid transaction hash" unless
        transaction_hash.match?(/\A0x[0-9a-fA-F]{64}\z/)

      receipt = wait_for_receipt(transaction_hash)
      raise Error, "Token-status transaction failed on the local chain" unless
        receipt.is_a?(Hash) && receipt["status"] == "0x1"

      transaction_hash
    end

    private def validate_configuration
      unless @uri.scheme == "http" && LOOPBACK_HOSTS.include?(@uri.host) &&
             @uri.userinfo.nil? && [nil, "", "/"].include?(@uri.path) && @uri.query.nil?
        raise Error, "Token-status RPC must use HTTP on a loopback host; this proof of concept is local-only"
      end
      return if @contract_address.match?(/\A0x[0-9a-fA-F]{40}\z/)

      raise Error, "Invalid token-status contract address"
    end

    private def ensure_local_chain
      chain_id = rpc("eth_chainId", [])
      raise Error, "Token-status RPC is not the local chain (expected chain ID 31337)" unless chain_id == CHAIN_ID
    end

    private def local_accounts
      rpc("eth_accounts", [])
    end

    private def wait_for_receipt(transaction_hash)
      20.times do
        receipt = rpc("eth_getTransactionReceipt", [transaction_hash])
        return receipt if receipt

        sleep 0.1
      end
      raise Error, "Timed out waiting for token-status transaction confirmation"
    end

    private def rpc(method, params)
      @request_id += 1
      request = Net::HTTP::Post.new(@uri)
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(jsonrpc: "2.0", id: @request_id, method: method, params: params)

      http = Net::HTTP.new(@uri.host, @uri.port, nil)
      http.open_timeout = 2
      http.read_timeout = 3
      response = http.start do |connection|
        connection.request(request)
      end
      raise Error, "Local chain RPC returned HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

      body = JSON.parse(response.body)
      raise Error, "Local chain RPC returned an error: #{body.dig('error', 'message')}" if body["error"]
      raise Error, "Local chain RPC returned an invalid response" if
        body["id"] != @request_id || !body.key?("result")

      body["result"]
    rescue JSON::ParserError
      raise Error, "Local chain RPC returned invalid JSON"
    rescue IOError, SystemCallError, Timeout::Error => e
      raise Error, "Could not reach local chain RPC: #{e.message}"
    end
  end
end
