class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment_item

  validates :value, presence: true,
                    numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 120 }
  validates :assessment_item_id, uniqueness: { scope: :enrollment_id, message: "already has a grade for this enrollment" }
  validate :assessment_item_must_belong_to_enrollment_course

  private

  def assessment_item_must_belong_to_enrollment_course
    return if enrollment.nil? || assessment_item.nil?

    if enrollment.course_id != assessment_item.course_id
      errors.add(:assessment_item, "must belong to the enrollment's course")
    end
  end
end
