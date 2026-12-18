# frozen_string_literal: true

module UnconditionalLove
  class Relationship
    attr_reader :participants

    def initialize(first:, second:)
      @participants = [normalize_participant(first), normalize_participant(second)]
      raise ArgumentError, "participants must be distinct" if @participants[0] == @participants[1]

      @participants.freeze
      freeze
    end

    private def normalize_participant(participant)
      unless participant.is_a?(String) && !participant.strip.empty?
        raise ArgumentError, "participants must be non-empty strings"
      end

      participant.dup.freeze
    end
  end

  class Scenario
    QUALITIES = %i[
      honest
      non_coercive
      acceptance_is_unconditional
      respects_boundaries
    ].freeze

    attr_reader :qualities

    def initialize(honest:, non_coercive:, acceptance_is_unconditional:, respects_boundaries:)
      @qualities = {
        honest: honest,
        non_coercive: non_coercive,
        acceptance_is_unconditional: acceptance_is_unconditional,
        respects_boundaries: respects_boundaries,
      }

      @qualities.each do |quality, value|
        next if [true, false].include?(value)

        raise ArgumentError, "#{quality} must be true or false"
      end

      @qualities.freeze
      freeze
    end

    def aligned?
      qualities.values.all?
    end

    def unmet_qualities
      qualities.filter_map { |quality, met| quality unless met }.freeze
    end
  end
end
