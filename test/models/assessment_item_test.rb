require "test_helper"

class AssessmentItemTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.ai@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS301", name: "Algorithms", semester: "Fall2026"
    )
    @other_course = Course.create!(
      instructor: @instructor, code: "CS302", name: "Compilers", semester: "Fall2026"
    )
  end

  test "validates title presence, length, and uniqueness per course" do
    assert_not AssessmentItem.new(course: @course, title: "", weight: 0.2).valid?
    assert_not AssessmentItem.new(course: @course, title: "x" * 31, weight: 0.2).valid?

    AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.3)
    assert_not AssessmentItem.new(course: @course, title: "Midterm", weight: 0.2).valid?
    assert AssessmentItem.new(course: @other_course, title: "Midterm", weight: 0.3).valid?
  end

  test "validates weight between 0 and 1" do
    assert AssessmentItem.new(course: @course, title: "Zero", weight: 0.0).valid?
    assert AssessmentItem.new(course: @course, title: "Full", weight: 1.0).valid?
    assert_not AssessmentItem.new(course: @course, title: "Neg", weight: -0.01).valid?
    assert_not AssessmentItem.new(course: @course, title: "Over", weight: 1.01).valid?
  end

  test "rejects changes taking course total weight above 1.0 with float tolerance" do
    # 0.1 + 0.2 + 0.3 + 0.4 in IEEE 754 floats is a classic rounding edge case.
    AssessmentItem.create!(course: @course, title: "A1", weight: 0.1)
    AssessmentItem.create!(course: @course, title: "A2", weight: 0.2)
    AssessmentItem.create!(course: @course, title: "A3", weight: 0.3)
    a4 = AssessmentItem.new(course: @course, title: "A4", weight: 0.4)
    assert a4.save
    assert @course.weights_complete?

    over = AssessmentItem.new(course: @course, title: "Extra", weight: 0.05)
    assert_not over.valid?
    assert_includes over.errors[:weight].join, "100%"

    # Updating an existing item to a smaller or equal weight is allowed.
    assert a4.update(weight: 0.35)
    assert_not @course.weights_complete?
  end
end
