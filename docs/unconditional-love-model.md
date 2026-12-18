# Unconditional love: conceptual Ruby model

This standalone example treats pure, true, unconditional love as a guiding
concept—not as part of Stripe's API or as a test of whether a real person or
relationship is loving. Its small model has two pieces:

- `Relationship` records two distinct participant labels without inferring
  anything about their relationship.
- `Scenario` records whether an interaction is honest, non-coercive,
  unconditionally accepting, and respectful of boundaries.

The checklist is intentionally simple: all four qualities must be true for a
scenario to be aligned. Unconditional care does not mean consent is optional,
that someone must stay in a relationship, or that they must accept harm.
`unmet_qualities` identifies which checklist items were marked false; it does
not make a judgment about either participant.

```ruby
require_relative "../examples/conceptual_models/unconditional_love"

relationship = UnconditionalLove::Relationship.new(
  first: "Person A",
  second: "Person B"
)

scenario = UnconditionalLove::Scenario.new(
  honest: true,
  non_coercive: true,
  acceptance_is_unconditional: true,
  respects_boundaries: true
)

scenario.aligned? # => true
scenario.unmet_qualities # => []
```

The example has no network access, persistence, or connection to Stripe
resources.
