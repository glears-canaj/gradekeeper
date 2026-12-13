class GradeCalculator
  Result = Data.define(:overall, :status, :graded_weight, :total_weight, :graded_count, :item_count) do
    def graded_percentage
      (graded_weight * 100.0).round(1)
    end

    def final?
      status == :final
    end

    def provisional?
      status == :provisional
    end

    def not_graded?
      status == :not_graded
    end

    def display
      case status
      when :final
        format("%.1f", overall)
      when :provisional
        format("%.1f (provisional, %.1f%% graded)", overall, graded_percentage)
      else
        "Not graded"
      end
    end
  end

  def self.for(enrollment)
    new(enrollment).call
  end

  def initialize(enrollment)
    @enrollment = enrollment
  end

  def call
    items = @enrollment.course.assessment_items.to_a
    grades = @enrollment.grades.loaded? ? @enrollment.grades.to_a : @enrollment.grades.includes(:assessment_item).to_a

    total_weight = items.sum(&:weight)
    graded_weight = grades.sum { |grade| grade.assessment_item.weight }

    if grades.empty? || graded_weight <= 0.0
      return Result.new(
        overall: nil,
        status: :not_graded,
        graded_weight: 0.0,
        total_weight: total_weight,
        graded_count: grades.size,
        item_count: items.size
      )
    end

    weighted_sum = grades.sum { |grade| grade.assessment_item.weight * grade.value }
    overall = (weighted_sum / graded_weight).round(1)

    all_items_graded = items.any? && grades.size >= items.size
    weights_complete = (total_weight - 1.0).abs <= AssessmentItem::WEIGHT_TOLERANCE
    status = (all_items_graded && weights_complete) ? :final : :provisional

    Result.new(
      overall: overall,
      status: status,
      graded_weight: graded_weight,
      total_weight: total_weight,
      graded_count: grades.size,
      item_count: items.size
    )
  end
end
