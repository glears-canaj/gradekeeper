class User < ApplicationRecord
  EMAIL_REGEX = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/
  MAX_COMBINED_NAME_LENGTH = 50

  has_secure_password

  generates_token_for :api_session, expires_in: 24.hours do
    password_salt&.last(10)
  end

  enum :role, { student: "student", instructor: "instructor" }, validate: true

  has_many :sessions, dependent: :destroy
  has_many :taught_courses, class_name: "Course", foreign_key: :instructor_id,
           dependent: :destroy, inverse_of: :instructor
  has_many :enrollments, foreign_key: :student_id, dependent: :destroy, inverse_of: :student
  has_many :enrolled_courses, through: :enrollments, source: :course

  normalizes :email, with: ->(value) { value.strip.downcase }
  normalizes :name, :surname, with: ->(value) { value.strip }

  validates :name, presence: true, length: { maximum: 30 }
  validates :surname, presence: true, length: { maximum: 30 }
  validate :combined_name_length

  validates :email, presence: true,
                    format: { with: EMAIL_REGEX, message: "must be a valid email address" },
                    uniqueness: { case_sensitive: false }

  validates :password, length: { minimum: 8 }, if: :password_required?
  validate :password_complexity, if: :password_required?

  def full_name
    "#{name} #{surname}"
  end

  private

  def password_required?
    new_record? || password.present?
  end

  def combined_name_length
    return if name.blank? || surname.blank?

    if name.length + surname.length > MAX_COMBINED_NAME_LENGTH
      errors.add(:base, "Name and surname combined must not exceed #{MAX_COMBINED_NAME_LENGTH} characters")
    end
  end

  def password_complexity
    return if password.blank?

    unless password.match?(/[A-Z]/) && password.match?(/[a-z]/) && password.match?(/\d/)
      errors.add(:password, "must include at least one uppercase letter, one lowercase letter, and one digit")
    end
  end
end
