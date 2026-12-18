# frozen_string_literal: true

$LOAD_PATH.unshift(File.expand_path("lib", __dir__))

require_relative "app/account_token_app"

run Stripe::AccountTokenApp
