require "test_helper"

class GradeCalculatorTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.gc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.gc@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS701", name: "Calculus", semester: "Fall2026"
    )
    @enrollment = Enrollment.create!(student: @student, course: @course)
  end

  test "returns not_graded when enrollment has no grades" do
    AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.5)
    result = GradeCalculator.for(@enrollment)

    assert result.not_graded?
    assert_nil result.overall
    assert_equal "Not graded", result.display
  end

  test "computes exact final weighted average from the brief example" do
    midterm = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.25)
    project = AssessmentItem.create!(course: @course, title: "Project", weight: 0.35)
    final_exam = AssessmentItem.create!(course: @course, title: "Final Exam", weight: 0.40)

    Grade.create!(enrollment: @enrollment, assessment_item: midterm, value: 80)
    Grade.create!(enrollment: @enrollment, assessment_item: project, value: 70)
    Grade.create!(enrollment: @enrollment, assessment_item: final_exam, value: 90)

    result = GradeCalculator.for(@enrollment)
    assert result.final?
    assert_equal 80.5, result.overall
    assert_equal "80.5", result.display
  end

  test "marks overall grade provisional when not every item is graded" do
    midterm = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.25)
    project = AssessmentItem.create!(course: @course, title: "Project", weight: 0.35)
    AssessmentItem.create!(course: @course, title: "Final Exam", weight: 0.40)

    Grade.create!(enrollment: @enrollment, assessment_item: midterm, value: 80)
    Grade.create!(enrollment: @enrollment, assessment_item: project, value: 70)

    result = GradeCalculator.for(@enrollment)
    assert result.provisional?
    # (0.25*80 + 0.35*70) / 0.60 = 44.5 / 0.60 = 74.166... -> 74.2
    assert_equal 74.2, result.overall
    assert_equal 60.0, result.graded_percentage
    assert_equal "74.2 (provisional, 60.0% graded)", result.display
  end

  test "marks overall grade provisional when course weights are under 100%" do
    midterm = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.5)
    Grade.create!(enrollment: @enrollment, assessment_item: midterm, value: 90)

    result = GradeCalculator.for(@enrollment)
    assert result.provisional?
    assert_equal 90.0, result.overall
    assert_equal 50.0, result.graded_percentage
  end

  test "allows overall grade above 100 when bonus points are scored" do
    only_item = AssessmentItem.create!(course: @course, title: "Final", weight: 1.0)
    Grade.create!(enrollment: @enrollment, assessment_item: only_item, value: 115)

    result = GradeCalculator.for(@enrollment)
    assert result.final?
    assert_equal 115.0, result.overall
  end
end
