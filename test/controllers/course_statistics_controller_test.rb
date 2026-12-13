require "test_helper"

class CourseStatisticsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.statc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.statc@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @course = Course.create!(
      instructor: @instructor, code: "CS951", name: "Public Stats", semester: "Fall2026"
    )
    item = AssessmentItem.create!(course: @course, title: "Exam", weight: 1.0)
    enrollment = Enrollment.create!(student: @student, course: @course)
    Grade.create!(enrollment: enrollment, assessment_item: item, value: 84)
  end

  test "returns course statistics JSON without authentication" do
    get course_statistics_path(@course), headers: { "Accept" => "application/json" }
    assert_response :ok

    body = response.parsed_body
    assert_equal "CS951", body["course_code"]
    assert_equal "Fall 2026", body["semester"]
    assert_equal 1, body["count"]
    assert_equal 84, body["min"]
    assert_equal 84, body["max"]
    assert_equal 84.0, body["mean"]
    assert_equal 0.0, body["std_dev"]
  end

  test "returns 404 JSON for unknown course" do
    get course_statistics_path(course_id: 999999), headers: { "Accept" => "application/json" }
    assert_response :not_found
    assert_equal "Course not found.", response.parsed_body["error"]
  end
end
