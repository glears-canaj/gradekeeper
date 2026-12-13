class Course < ApplicationRecord
  belongs_to :instructor, class_name: "User", inverse_of: :taught_courses
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments
  has_many :assessment_items, dependent: :destroy
  has_many :grades, through: :enrollments

  normalizes :code, :name, with: ->(value) { value.strip }
  normalizes :semester, with: ->(value) { Semester.normalize(value) || value.strip }

  before_validation :combine_semester_parts

  validates :code, presence: true, length: { in: 5..6 }, uniqueness: true
  validates :name, presence: true, length: { maximum: 50 }
  validates :semester, presence: true, length: { maximum: 10 }
  validates :catalog_data, length: { maximum: 500 }, allow_blank: true

  validate :semester_must_be_valid
  validate :instructor_must_have_instructor_role

  def semester_object
    Semester.parse(semester)
  end

  def semester_term
    @semester_term || semester_object&.term || Semester.current.term
  end

  def semester_year
    @semester_year || semester_object&.year || Semester.current.year
  end

  def semester_term=(value)
    @semester_term = value
  end

  def semester_year=(value)
    @semester_year = value
  end

  def semester_display
    semester_object&.display || semester
  end

  def total_weight
    assessment_items.sum(:weight)
  end

  def total_weight_percentage
    (total_weight * 100).round(1)
  end

  def weights_complete?
    (total_weight - 1.0).abs <= AssessmentItem::WEIGHT_TOLERANCE
  end

  private

  def combine_semester_parts
    return if @semester_term.nil? && @semester_year.nil?

    term = @semester_term.to_s.strip
    year = @semester_year.to_s.strip
    self.semester = "#{term}#{year}"
  end

  def semester_must_be_valid
    return if semester.blank?

    unless Semester.valid?(semester)
      errors.add(:semester, "must be a valid term and year (e.g. Fall2026)")
    end
  end

  def instructor_must_have_instructor_role
    return if instructor.nil?

    unless instructor.instructor?
      errors.add(:instructor, "must have instructor role")
    end
  end
end
