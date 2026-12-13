require "test_helper"

class CourseStatisticsTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.stat@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student1 = User.create!(
      name: "Andi", surname: "Marku", email: "andi.stat@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @student2 = User.create!(
      name: "Besa", surname: "Leka", email: "besa.stat@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS950", name: "Stats Course", semester: "Fall2026"
    )
    @item1 = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.5)
    @item2 = AssessmentItem.create!(course: @course, title: "Final", weight: 0.5)
    @e1 = Enrollment.create!(student: @student1, course: @course)
    @e2 = Enrollment.create!(student: @student2, course: @course)
  end

  test "returns zero count and nil metrics when course has no grades" do
    result = CourseStatistics.for(@course)
    assert_equal 0, result.count
    assert_nil result.min
    assert_nil result.max
    assert_nil result.mean
    assert_nil result.std_dev
  end

  test "computes count, min, max, mean, and population standard deviation in Ruby" do
    # Values: [60, 80, 80, 100] -> mean = 80.0, variance = (400 + 0 + 0 + 400)/4 = 200, std_dev = sqrt(200) = 14.14
    Grade.create!(enrollment: @e1, assessment_item: @item1, value: 60)
    Grade.create!(enrollment: @e1, assessment_item: @item2, value: 80)
    Grade.create!(enrollment: @e2, assessment_item: @item1, value: 80)
    Grade.create!(enrollment: @e2, assessment_item: @item2, value: 100)

    result = CourseStatistics.for(@course)
    assert_equal 4, result.count
    assert_equal 60, result.min
    assert_equal 100, result.max
    assert_in_delta 80.0, result.mean, 0.001
    assert_in_delta 14.14, result.std_dev, 0.001
  end

  test "returns 0.0 standard deviation for a single grade" do
    Grade.create!(enrollment: @e1, assessment_item: @item1, value: 90)
    result = CourseStatistics.for(@course)

    assert_equal 1, result.count
    assert_equal 90, result.min
    assert_equal 90, result.max
    assert_in_delta 90.0, result.mean, 0.001
    assert_in_delta 0.0, result.std_dev, 0.001
  end
end
