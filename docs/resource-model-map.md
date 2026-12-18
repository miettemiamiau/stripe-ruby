# Stripe Ruby resource model

The SDK's resource classes are API wrappers, not Active Record-style models.
They represent Stripe API objects and are grouped by their source directory.
The map below shows how resource wrappers sit in the request/response path;
the catalog groups every file under `lib/stripe/resources/` by API area.

```mermaid
flowchart TD
  app[Application code] --> client[StripeClient]
  client --> request[Request and response handling]
  request --> api[Stripe API]
  api --> response[API response]
  response --> convert[Object conversion]
  convert --> object[StripeObject]
  object --> api_resource[APIResource]
  api_resource --> singleton[SingletonAPIResource]
  api_resource --> v1[Version 1 endpoint-backed classes]
  api_resource --> v2[Version 2 endpoint-backed classes]
  object --> values[Embedded and value objects]

  subgraph v1areas[Version 1 resource areas]
    core[Core v1]
    apps[Apps]
    billing[Billing]
    billing_portal[Billing Portal]
    checkout[Checkout]
    climate[Climate]
    entitlements[Entitlements]
    financial[Financial Connections]
    forwarding[Forwarding]
    identity[Identity]
    issuing[Issuing]
    product_catalog[Product Catalog]
    radar[Radar]
    reporting[Reporting]
    reserve[Reserve]
    sigma[Sigma]
    tax[Tax]
    terminal[Terminal]
    test_helpers[Test Helpers]
    three_d_secure[3D Secure]
    treasury[Treasury]
  end

  v1 --> core
  v1 --> apps
  v1 --> billing
  v1 --> billing_portal
  v1 --> checkout
  v1 --> climate
  v1 --> entitlements
  v1 --> financial
  v1 --> forwarding
  v1 --> identity
  v1 --> issuing
  v1 --> product_catalog
  v1 --> radar
  v1 --> reporting
  v1 --> reserve
  v1 --> sigma
  v1 --> tax
  v1 --> terminal
  v1 --> test_helpers
  v1 --> three_d_secure
  v1 --> treasury
  v2 --> v2areas[Core, Billing, Commerce, Money Management, Vault]
```

`APIResource` inherits from `StripeObject`; `SingletonAPIResource` handles
endpoints that do not use an object ID. Some files also define embedded or
value-object classes that inherit directly from `StripeObject`. Area nodes are
package groupings, not claims about relationships between Stripe objects. V2
resources use the `StripeClient` request interface and have their own endpoint
paths.

## Resource files by API area

Each path below identifies a resource implementation file; the main Ruby class
is defined in that file. Some files define value-object classes rather than
endpoint-backed resources. Nested value objects declared within a resource file
are not listed separately.

| API area | Resource files |
| --- | --- |
| Core v1 | `account.rb`, `account_link.rb`, `account_session.rb`, `apple_pay_domain.rb`, `application.rb`, `application_fee.rb`, `application_fee_refund.rb`, `balance.rb`, `balance_settings.rb`, `balance_transaction.rb`, `bank_account.rb`, `capability.rb`, `card.rb`, `cash_balance.rb`, `charge.rb`, `confirmation_token.rb`, `connect_collection_transfer.rb`, `country_spec.rb`, `coupon.rb`, `credit_note.rb`, `credit_note_line_item.rb`, `customer.rb`, `customer_balance_transaction.rb`, `customer_cash_balance_transaction.rb`, `customer_session.rb`, `discount.rb`, `dispute.rb`, `ephemeral_key.rb`, `event.rb`, `exchange_rate.rb`, `file.rb`, `file_link.rb`, `funding_instructions.rb`, `invoice.rb`, `invoice_item.rb`, `invoice_line_item.rb`, `invoice_payment.rb`, `invoice_rendering_template.rb`, `line_item.rb`, `login_link.rb`, `mandate.rb`, `payment_attempt_record.rb`, `payment_intent.rb`, `payment_intent_amount_details_line_item.rb`, `payment_link.rb`, `payment_method.rb`, `payment_method_configuration.rb`, `payment_method_domain.rb`, `payment_record.rb`, `payout.rb`, `person.rb`, `plan.rb`, `price.rb`, `product.rb`, `product_feature.rb`, `promotion_code.rb`, `quote.rb`, `refund.rb`, `reserve_transaction.rb`, `review.rb`, `setup_attempt.rb`, `setup_intent.rb`, `shipping_rate.rb`, `source.rb`, `source_mandate_notification.rb`, `source_transaction.rb`, `subscription.rb`, `subscription_item.rb`, `subscription_schedule.rb`, `tax_code.rb`, `tax_deducted_at_source.rb`, `tax_id.rb`, `tax_rate.rb`, `token.rb`, `topup.rb`, `transfer.rb`, `transfer_reversal.rb`, `webhook_endpoint.rb` |
| Apps | `apps/install.rb`, `apps/secret.rb` |
| Billing | `billing/alert.rb`, `billing/alert_triggered.rb`, `billing/credit_balance_summary.rb`, `billing/credit_balance_transaction.rb`, `billing/credit_grant.rb`, `billing/feedback_option.rb`, `billing/meter.rb`, `billing/meter_event.rb`, `billing/meter_event_adjustment.rb`, `billing/meter_event_summary.rb` |
| Billing Portal | `billing_portal/configuration.rb`, `billing_portal/session.rb` |
| Checkout | `checkout/session.rb` |
| Climate | `climate/order.rb`, `climate/product.rb`, `climate/supplier.rb` |
| Entitlements | `entitlements/active_entitlement.rb`, `entitlements/active_entitlement_summary.rb`, `entitlements/feature.rb` |
| Financial Connections | `financial_connections/account.rb`, `financial_connections/account_owner.rb`, `financial_connections/account_ownership.rb`, `financial_connections/authorization.rb`, `financial_connections/session.rb`, `financial_connections/transaction.rb` |
| Forwarding | `forwarding/request.rb` |
| Identity | `identity/verification_report.rb`, `identity/verification_session.rb` |
| Issuing | `issuing/authorization.rb`, `issuing/card.rb`, `issuing/cardholder.rb`, `issuing/dispute.rb`, `issuing/personalization_design.rb`, `issuing/physical_bundle.rb`, `issuing/token.rb`, `issuing/transaction.rb` |
| Product Catalog | `product_catalog/trial_offer.rb` |
| Radar | `radar/early_fraud_warning.rb`, `radar/payment_evaluation.rb`, `radar/value_list.rb`, `radar/value_list_item.rb` |
| Reporting | `reporting/report_run.rb`, `reporting/report_type.rb` |
| Reserve | `reserve/hold.rb`, `reserve/plan.rb`, `reserve/release.rb` |
| Sigma | `sigma/scheduled_query_run.rb` |
| Tax | `tax/association.rb`, `tax/calculation.rb`, `tax/calculation_line_item.rb`, `tax/location.rb`, `tax/registration.rb`, `tax/settings.rb`, `tax/transaction.rb`, `tax/transaction_line_item.rb` |
| Terminal | `terminal/configuration.rb`, `terminal/connection_token.rb`, `terminal/location.rb`, `terminal/onboarding_link.rb`, `terminal/reader.rb` |
| Test Helpers | `test_helpers/test_clock.rb` |
| 3D Secure | `three_d_secure/authentication.rb` |
| Treasury | `treasury/credit_reversal.rb`, `treasury/debit_reversal.rb`, `treasury/financial_account.rb`, `treasury/financial_account_features.rb`, `treasury/inbound_transfer.rb`, `treasury/outbound_payment.rb`, `treasury/outbound_transfer.rb`, `treasury/received_credit.rb`, `treasury/received_debit.rb`, `treasury/transaction.rb`, `treasury/transaction_entry.rb` |
| V2 Billing | `v2/billing/meter_event.rb`, `v2/billing/meter_event_adjustment.rb`, `v2/billing/meter_event_session.rb` |
| V2 Commerce | `v2/commerce/product_catalog_import.rb` |
| V2 Core | `v2/core/account.rb`, `v2/core/account_link.rb`, `v2/core/account_person.rb`, `v2/core/account_person_token.rb`, `v2/core/account_token.rb`, `v2/core/claimable_sandbox.rb`, `v2/core/event.rb`, `v2/core/event_base.rb`, `v2/core/event_destination.rb`, `v2/core/event_notification.rb` |
| V2 Core Vault | `v2/core/vault/gb_bank_account.rb`, `v2/core/vault/us_bank_account.rb` |
| V2 Money Management | `v2/money_management/adjustment.rb`, `v2/money_management/financial_account.rb`, `v2/money_management/financial_address.rb`, `v2/money_management/financial_address_credit_simulation.rb`, `v2/money_management/inbound_transfer.rb`, `v2/money_management/outbound_payment.rb`, `v2/money_management/outbound_setup_intent.rb`, `v2/money_management/payout_intent.rb`, `v2/money_management/payout_method.rb`, `v2/money_management/payout_methods_bank_account_spec.rb`, `v2/money_management/received_credit.rb`, `v2/money_management/recipient_verification.rb`, `v2/money_management/transaction.rb`, `v2/money_management/transaction_entry.rb` |
| V2 Shared | `v2/amount.rb`, `v2/deleted_object.rb` |

The resource loader in `lib/stripe/resources.rb` is the authoritative list of
files loaded by the SDK. Update this map when resource areas or files change.
