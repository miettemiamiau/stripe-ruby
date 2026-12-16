# typed: ignore
# frozen_string_literal: true

require "json"
require "securerandom"
require "sinatra/base"
require "stripe"
require_relative "token_status_chain"

module Stripe
  class AccountTokenApp < Sinatra::Base
    set :public_folder, ::File.expand_path("public", __dir__)
    set :sessions, secret: ENV.fetch("SESSION_SECRET") { ::SecureRandom.hex(32) },
                   httponly: true,
                   same_site: :strict,
                   secure: ENV["APP_ENV"] == "production"

    before do
      halt 400, "HTTPS required" if ENV["APP_ENV"] == "production" && !request.secure?

      headers["Content-Security-Policy"] =
        "default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'"
      headers["Referrer-Policy"] = "no-referrer"
      headers["X-Content-Type-Options"] = "nosniff"
      headers["X-Frame-Options"] = "DENY"
      headers["Cache-Control"] = "no-store"
    end

    get "/" do
      send_file ::File.join(settings.public_folder, "index.html")
    end

    get "/api/csrf" do
      content_type :json
      session[:csrf] ||= ::SecureRandom.hex(32)
      JSON.generate(token: session[:csrf])
    end

    post "/api/accounts" do
      content_type :json
      validate_csrf_token
      create_account_response(request.body.read)
    rescue JSON::ParserError
      halt 422, JSON.generate(error: "Invalid request body")
    rescue KeyError => e
      halt 422, JSON.generate(error: "Missing required field: #{e.key}")
    rescue Stripe::StripeError => e
      halt 502, JSON.generate(error: e.message)
    end

    private def validate_csrf_token
      supplied_token = request.get_header("HTTP_X_CSRF_TOKEN")
      valid_token = supplied_token && session[:csrf] &&
                    Rack::Utils.secure_compare(supplied_token, session[:csrf])
      halt 403, JSON.generate(error: "Invalid CSRF token") unless valid_token
    end

    private def create_account_response(body)
      payload = JSON.parse(body)
      contact_email = payload.fetch("contact_email").strip
      contact_phone = payload.fetch("contact_phone").strip
      display_name = payload.fetch("display_name").strip
      if [contact_email, contact_phone, display_name].any?(&:empty?)
        halt 422, JSON.generate(error: "Contact email, phone, and display name are required")
      end

      token = create_account_token(contact_email, contact_phone, display_name)
      account = create_account(token)
      used, failure = verified_account_token_status(account.id, token.id)
      return failure if failure

      publish_account_token_status(account.id, used)
    end

    private def verified_account_token_status(account_id, token_id)
      [account_token_used(token_id), nil]
    rescue Stripe::StripeError => e
      status 502
      [
        nil,
        JSON.generate(
          error: "Stripe created account #{account_id}, but token status could not be verified: #{e.message}",
          account_id: account_id,
          blockchain_recorded: false
        ),
      ]
    end

    private def publish_account_token_status(account_id, used)
      record_id = ::SecureRandom.hex(32)
      begin
        transaction_hash = TokenStatusChain.new.publish(record_id, used: used)
      rescue TokenStatusChain::Error => e
        status 502
        return JSON.generate(
          error: "Stripe created account #{account_id}, but its token status was not recorded " \
                 "on the local chain: #{e.message}",
          account_id: account_id,
          blockchain_recorded: false
        )
      end

      status 201
      JSON.generate(
        account_id: account_id,
        account_token_used: used,
        blockchain_record_id: record_id,
        blockchain_transaction_hash: transaction_hash
      )
    end

    private def api_version
      ENV.fetch("STRIPE_API_VERSION", "2026-11-18.preview")
    end

    private def create_account_token(contact_email, contact_phone, display_name)
      client = StripeClient.new(
        ENV.fetch("STRIPE_PUBLISHABLE_KEY"),
        stripe_version: api_version
      )
      client.v2.core.account_tokens.create(
        contact_email: contact_email,
        contact_phone: contact_phone,
        display_name: display_name,
        identity: { entity_type: "individual" }
      )
    end

    private def create_account(token)
      client = StripeClient.new(
        ENV.fetch("STRIPE_SECRET_KEY"),
        stripe_version: api_version
      )
      client.v2.core.accounts.create(
        account_token: token.id,
        configuration: { merchant: {} }
      )
    end

    private def account_token_used(token_id)
      client = StripeClient.new(
        ENV.fetch("STRIPE_SECRET_KEY"),
        stripe_version: api_version
      )
      client.v2.core.account_tokens.retrieve(token_id).used
    end
  end
end
