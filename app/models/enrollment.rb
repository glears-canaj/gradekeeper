class Enrollment < ApplicationRecord
  belongs_to :student, class_name: "User", inverse_of: :enrollments
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :student_id, uniqueness: { scope: :course_id, message: "is already enrolled in this course" }
  validate :student_must_have_student_role

  private

  def student_must_have_student_role
    return if student.nil?

    unless student.student?
      errors.add(:student, "must have student role")
    end
  end
end
