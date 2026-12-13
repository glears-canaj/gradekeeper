class AssessmentItem < ApplicationRecord
  WEIGHT_TOLERANCE = 1e-6

  belongs_to :course
  has_many :grades, dependent: :destroy

  normalizes :title, with: ->(value) { value.strip }

  validates :title, presence: true, length: { maximum: 30 }, uniqueness: { scope: :course_id }
  validates :weight, presence: true,
                     numericality: { greater_than_or_equal_to: 0.0, less_than_or_equal_to: 1.0 }
  validate :course_total_weight_cannot_exceed_one

  private

  def course_total_weight_cannot_exceed_one
    return if course.nil? || weight.nil?

    other_weights = course.assessment_items.where.not(id: id).sum(:weight)
    if other_weights + weight.to_f > 1.0 + WEIGHT_TOLERANCE
      errors.add(:weight, "would cause the course total weight to exceed 100%")
    end
  end
end
