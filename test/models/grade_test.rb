require "test_helper"

class GradeTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.gr@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.gr@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS401", name: "Web Eng", semester: "Fall2026"
    )
    @other_course = Course.create!(
      instructor: @instructor, code: "CS402", name: "Cloud", semester: "Fall2026"
    )
    @enrollment = Enrollment.create!(student: @student, course: @course)
    @item = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.5)
    @other_item = AssessmentItem.create!(course: @other_course, title: "Midterm", weight: 0.5)
  end

  test "validates integer value from 0 to 120" do
    assert Grade.new(enrollment: @enrollment, assessment_item: @item, value: 0).valid?
    assert Grade.new(enrollment: @enrollment, assessment_item: @item, value: 120).valid?
    assert_not Grade.new(enrollment: @enrollment, assessment_item: @item, value: nil).valid?
    assert_not Grade.new(enrollment: @enrollment, assessment_item: @item, value: -1).valid?
    assert_not Grade.new(enrollment: @enrollment, assessment_item: @item, value: 121).valid?
    assert_not Grade.new(enrollment: @enrollment, assessment_item: @item, value: 85.5).valid?
  end

  test "prevents duplicate grade for the same enrollment and assessment item" do
    Grade.create!(enrollment: @enrollment, assessment_item: @item, value: 85)
    duplicate = Grade.new(enrollment: @enrollment, assessment_item: @item, value: 90)
    assert_not duplicate.valid?
    assert duplicate.errors[:assessment_item_id].any?
  end

  test "requires assessment item to belong to enrollment course" do
    mismatched = Grade.new(enrollment: @enrollment, assessment_item: @other_item, value: 80)
    assert_not mismatched.valid?
    assert_includes mismatched.errors[:assessment_item], "must belong to the enrollment's course"
  end
end
