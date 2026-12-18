# frozen_string_literal: true

require "test/unit"
require_relative "../examples/conceptual_models/unconditional_love"

class UnconditionalLoveTest < Test::Unit::TestCase
  def test_relationship_is_immutable_and_requires_distinct_participants
    relationship = UnconditionalLove::Relationship.new(first: "A", second: "B")

    assert_equal %w[A B], relationship.participants
    assert_predicate relationship, :frozen?
    assert_predicate relationship.participants, :frozen?
    assert_predicate relationship.participants.first, :frozen?
    assert_raises(ArgumentError) do
      UnconditionalLove::Relationship.new(first: "A", second: "A")
    end
  end

  def test_scenario_is_aligned_only_when_all_qualities_hold
    scenario = UnconditionalLove::Scenario.new(
      honest: true,
      non_coercive: true,
      acceptance_is_unconditional: true,
      respects_boundaries: true
    )

    assert_predicate scenario, :aligned?
    assert_empty scenario.unmet_qualities
    assert_predicate scenario.qualities, :frozen?
  end

  def test_scenario_reports_unmet_qualities_in_declaration_order
    scenario = UnconditionalLove::Scenario.new(
      honest: false,
      non_coercive: true,
      acceptance_is_unconditional: true,
      respects_boundaries: false
    )

    assert_not_predicate scenario, :aligned?
    assert_equal %i[honest respects_boundaries], scenario.unmet_qualities
  end

  def test_scenario_rejects_non_boolean_qualities
    assert_raises(ArgumentError) do
      UnconditionalLove::Scenario.new(
        honest: "yes",
        non_coercive: true,
        acceptance_is_unconditional: true,
        respects_boundaries: true
      )
    end
  end
end
