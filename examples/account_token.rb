# frozen_string_literal: true

# account_token.rb - create and use a V2 account token.
#
# In this example, we:
#   - create an account token with a publishable key
#   - retrieve the token to confirm its state
#   - pass the token to account create and update requests
#
# Use sandbox keys and replace the placeholders before running the example.

require "stripe"

publishable_key = "{{PUBLISHABLE_KEY}}"
secret_key = "{{SECRET_KEY}}"
api_version = "2026-11-18.preview"

publishable_client = Stripe::StripeClient.new(
  publishable_key,
  stripe_version: api_version
)

account_token = publishable_client.v2.core.account_tokens.create(
  contact_email: "owner@example.com",
  contact_phone: "+15555550100",
  display_name: "Example Account",
  identity: {
    entity_type: "individual",
  }
)

puts "Created account token: #{account_token.id}"

secret_client = Stripe::StripeClient.new(
  secret_key,
  stripe_version: api_version
)

account = secret_client.v2.core.accounts.create(
  account_token: account_token.id,
  configuration: {
    merchant: {},
  }
)

puts "Created account: #{account.id}"

secret_client.v2.core.accounts.update(
  account.id,
  account_token: account_token.id
)

retrieved_token = secret_client.v2.core.account_tokens.retrieve(account_token.id)
puts "Token used: #{retrieved_token.used}"
