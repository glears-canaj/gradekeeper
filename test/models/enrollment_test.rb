require "test_helper"

class EnrollmentTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.enr@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.enr@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS201", name: "Data Structures", semester: "Fall2026"
    )
  end

  test "valid enrollment saves and prevents duplicates" do
    assert Enrollment.create!(student: @student, course: @course).persisted?

    duplicate = Enrollment.new(student: @student, course: @course)
    assert_not duplicate.valid?
    assert duplicate.errors[:student_id].any?
  end

  test "rejects enrolling an instructor as a student" do
    enrollment = Enrollment.new(student: @instructor, course: @course)
    assert_not enrollment.valid?
    assert_includes enrollment.errors[:student], "must have student role"
  end
end
