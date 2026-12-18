# frozen_string_literal: true

require "test/unit"
require_relative "../examples/conceptual_models/unconditional_love"

class UnconditionalLoveTest < Test::Unit::TestCase
  FRAMEWORKS = %i[care_ethics autonomy_and_consent virtue_ethics justice_and_fairness].freeze

  def test_relationship_supports_multiple_contexts_and_is_immutable
    relationship = UnconditionalLove::Relationship.new(
      participants: %w[A B],
      type: :friendship
    )

    assert_equal %w[A B], relationship.participants
    assert_equal :friendship, relationship.type
    assert_predicate relationship, :frozen?
    assert_predicate relationship.participants, :frozen?
    assert_predicate relationship.participants.first, :frozen?

    self_love = UnconditionalLove::Relationship.new(participants: ["A"], type: :self_love)
    assert_equal ["A"], self_love.participants
  end

  def test_relationship_validates_participant_count_and_identity
    assert_raises(ArgumentError) do
      UnconditionalLove::Relationship.new(participants: %w[A A], type: :friendship)
    end
    assert_raises(ArgumentError) do
      UnconditionalLove::Relationship.new(participants: %w[A B], type: :self_love)
    end
  end

  def test_scenario_aligns_when_every_role_and_framework_is_aligned
    scenario = UnconditionalLove::Scenario.new(
      perspectives: perspectives,
      framework_assessments: framework_assessments
    )

    assert_predicate scenario, :aligned?
    assert_empty scenario.unmet_qualities
    assert_empty scenario.unmet_frameworks
    assert_predicate scenario, :frozen?
    assert_predicate scenario.perspectives, :frozen?
    assert_predicate scenario.framework_assessments, :frozen?
  end

  def test_scenario_keeps_disagreement_visible_across_perspectives
    qualities = UnconditionalLove::Scenario::QUALITIES.to_h { |quality| [quality, true] }
    qualities[:respects_boundaries] = false
    assessments = framework_assessments
    assessments[:autonomy_and_consent] = { status: :uncertain, rationale: "More context is needed." }

    scenario = UnconditionalLove::Scenario.new(
      perspectives: perspectives(receiver: qualities),
      framework_assessments: assessments
    )

    assert_not_predicate scenario, :aligned?
    assert_equal [:respects_boundaries], scenario.unmet_qualities[:receiver]
    assert_equal ["autonomy_and_consent"], scenario.unmet_frameworks
  end

  def test_scenario_requires_all_roles_and_valid_framework_assessments
    assert_raises(ArgumentError) do
      UnconditionalLove::Scenario.new(
        perspectives: { giver: qualities },
        framework_assessments: framework_assessments
      )
    end
    assert_raises(ArgumentError) do
      UnconditionalLove::Scenario.new(
        perspectives: perspectives,
        framework_assessments: { care_ethics: { status: :unknown, rationale: "Reason." } }
      )
    end
  end

  private def qualities
    UnconditionalLove::Scenario::QUALITIES.to_h { |quality| [quality, true] }
  end

  private def perspectives(overrides = {})
    UnconditionalLove::Scenario::PERSPECTIVES.to_h do |perspective|
      [perspective, overrides.fetch(perspective, qualities)]
    end
  end

  private def framework_assessments
    FRAMEWORKS.to_h do |framework|
      [framework, { status: :aligned, rationale: "Assessment recorded by the caller." }]
    end
  end
end
