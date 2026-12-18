# Unconditional love: conceptual Ruby model

This standalone example treats pure, true, unconditional love as a guiding
concept—not as part of Stripe's API or as a test of whether a real person or
relationship is loving. It records several perspectives without claiming to
infer another person's feelings:

- `Relationship` records participants and context: self-love, friendship,
  family, romantic, or community.
- `Scenario` records the same four qualities independently from the giver,
  receiver, shared-relationship, and observer perspectives.
- `framework_assessments` records caller-supplied assessments and rationales
  for named ethical lenses. The example uses care ethics, autonomy and consent,
  virtue ethics, and justice and fairness; callers can add other lenses.

`aligned?` only means all recorded role qualities are true and all supplied
framework assessments are marked `:aligned`. It is not a universal conclusion
about love. `unmet_qualities` and `unmet_frameworks` preserve disagreement and
uncertainty for further reflection. Framework names, statuses, and rationales
are supplied by the caller; the model does not infer a person's perspective.

Unconditional care does not mean consent is optional, that someone must stay
in a relationship, or that they must accept harm.

```ruby
require_relative "../examples/conceptual_models/unconditional_love"

relationship = UnconditionalLove::Relationship.new(
  participants: ["Person A", "Person B"],
  type: :romantic
)

scenario = UnconditionalLove::Scenario.new(
  perspectives: UnconditionalLove::Scenario::PERSPECTIVES.to_h do |perspective|
    [perspective, UnconditionalLove::Scenario::QUALITIES.to_h { |quality| [quality, true] }]
  end,
  framework_assessments: {
    care_ethics: { status: :aligned, rationale: "Care is attentive and non-coercive." },
    autonomy_and_consent: { status: :aligned, rationale: "Boundaries are respected." },
    virtue_ethics: { status: :aligned, rationale: "The interaction is honest." },
    justice_and_fairness: { status: :aligned, rationale: "Both people are treated fairly." },
  }
)

scenario.aligned? # => true
scenario.unmet_qualities # => {}
scenario.unmet_frameworks # => []
```

The example has no network access, persistence, or connection to Stripe
resources.
