# frozen_string_literal: true

module UnconditionalLove
  class Relationship
    TYPES = %i[self_love friendship family romantic community].freeze

    attr_reader :participants, :type

    def initialize(participants:, type:)
      raise ArgumentError, "unknown relationship type: #{type.inspect}" unless TYPES.include?(type)
      raise ArgumentError, "participants must be an array" unless participants.is_a?(Array)
      raise ArgumentError, "participants cannot be empty" if participants.empty?
      if type == :self_love && participants.length != 1
        raise ArgumentError, "self-love requires exactly one participant"
      end
      raise ArgumentError, "#{type} requires at least two participants" if
        type != :self_love && participants.length < 2

      @participants = participants.map { |participant| normalize_participant(participant) }
      raise ArgumentError, "participants must be distinct" unless @participants.uniq == @participants

      @participants.freeze
      @type = type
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
    PERSPECTIVES = %i[giver receiver shared observer].freeze
    QUALITIES = %i[
      honest
      non_coercive
      acceptance_is_unconditional
      respects_boundaries
    ].freeze
    FRAMEWORK_STATUSES = %i[aligned uncertain misaligned].freeze

    attr_reader :perspectives, :framework_assessments

    def initialize(perspectives:, framework_assessments:)
      @perspectives = normalize_perspectives(perspectives)
      @framework_assessments = normalize_framework_assessments(framework_assessments)
      freeze
    end

    def aligned?
      unmet_qualities.empty? && unmet_frameworks.empty?
    end

    def unmet_qualities
      perspectives.each_with_object({}) do |(perspective, qualities), unmet|
        missed = qualities.filter_map { |quality, met| quality unless met }
        unmet[perspective] = missed.freeze unless missed.empty?
      end.freeze
    end

    def unmet_frameworks
      framework_assessments.filter_map do |framework, assessment|
        framework unless assessment[:status] == :aligned
      end.freeze
    end

    def normalize_perspectives(perspectives)
      unless perspectives.is_a?(Hash) && perspectives.length == PERSPECTIVES.length &&
             PERSPECTIVES.all? { |perspective| perspectives.key?(perspective) }
        raise ArgumentError, "perspectives must include exactly: #{PERSPECTIVES.join(', ')}"
      end

      perspectives.each_with_object({}) do |(perspective, qualities), result|
        unless qualities.is_a?(Hash) && qualities.length == QUALITIES.length &&
               QUALITIES.all? { |quality| qualities.key?(quality) }
          raise ArgumentError, "#{perspective} must include exactly: #{QUALITIES.join(', ')}"
        end

        qualities.each do |quality, value|
          next if [true, false].include?(value)

          raise ArgumentError, "#{perspective}.#{quality} must be true or false"
        end
        result[perspective] = qualities.dup.freeze
      end.freeze
    end

    def normalize_framework_assessments(assessments)
      unless assessments.is_a?(Hash) && !assessments.empty?
        raise ArgumentError, "framework_assessments must be a non-empty hash"
      end

      assessments.each_with_object({}) do |(framework, assessment), result|
        name = normalize_framework_name(framework)
        raise ArgumentError, "framework names must be distinct" if result.key?(name)

        result[name] = normalize_framework_assessment(framework, assessment)
      end.freeze
    end

    private def normalize_framework_name(framework)
      unless framework.is_a?(Symbol) || (framework.is_a?(String) && !framework.strip.empty?)
        raise ArgumentError, "framework names must be non-empty strings or symbols"
      end

      framework.to_s.freeze
    end

    private def normalize_framework_assessment(framework, assessment)
      unless assessment.is_a?(Hash) && assessment.length == 2 &&
             assessment.key?(:rationale) && assessment.key?(:status)
        raise ArgumentError, "#{framework} must include status and rationale"
      end
      unless FRAMEWORK_STATUSES.include?(assessment[:status])
        raise ArgumentError, "#{framework}.status must be one of #{FRAMEWORK_STATUSES.join(', ')}"
      end
      unless assessment[:rationale].is_a?(String) && !assessment[:rationale].strip.empty?
        raise ArgumentError, "#{framework}.rationale must be a non-empty string"
      end

      {
        status: assessment[:status],
        rationale: assessment[:rationale].dup.freeze,
      }.freeze
    end
  end
end
