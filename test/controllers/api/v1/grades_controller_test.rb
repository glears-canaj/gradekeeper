require "test_helper"

class Api::V1::GradesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.apigr@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.apigr@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.apigr@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )

    @course = Course.create!(instructor: @instructor1, code: "CS920", name: "Web", semester: "Fall2026")
    @other_course = Course.create!(instructor: @instructor2, code: "CS921", name: "AI", semester: "Fall2026")

    @midterm = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.4)
    @final = AssessmentItem.create!(course: @course, title: "Final Exam", weight: 0.6)
    @other_item = AssessmentItem.create!(course: @other_course, title: "Midterm", weight: 0.5)

    @enrollment = Enrollment.create!(student: @student, course: @course)
    @other_enrollment = Enrollment.create!(student: @student, course: @other_course)
    @existing_grade = Grade.create!(enrollment: @enrollment, assessment_item: @midterm, value: 75)

    @instructor1_token = @instructor1.generate_token_for(:api_session)
    @student_token = @student.generate_token_for(:api_session)
  end

  test "forbids students and requires authentication" do
    post api_v1_grades_path, params: { grades: [] }, as: :json
    assert_response :unauthorized

    post api_v1_grades_path,
         params: { grades: [] },
         headers: { "Authorization" => "Bearer #{@student_token}" },
         as: :json
    assert_response :forbidden
  end

  test "instructor can create new grades and update existing grades in one batch" do
    payload = {
      grades: [
        {
          student_id: @student.id,
          course_code: "CS920",
          semester: "Fall 2026",
          assessment_title: "Midterm",
          grade: 88
        },
        {
          student_id: @student.id,
          course_code: "CS920",
          semester: "Fall2026",
          assessment_title: "Final Exam",
          grade: 94
        }
      ]
    }

    assert_difference -> { Grade.count }, 1 do
      post api_v1_grades_path,
           params: payload,
           headers: { "Authorization" => "Bearer #{@instructor1_token}" },
           as: :json
    end

    assert_response :ok
    assert_equal 2, response.parsed_body["saved_count"]
    assert_equal 88, @existing_grade.reload.value
    assert_equal 94, @enrollment.grades.find_by!(assessment_item: @final).value
  end

  test "rolls back entire transaction and lists every bad entry by index" do
    payload = {
      grades: [
        {
          student_id: @student.id,
          course_code: "CS920",
          semester: "Fall2026",
          assessment_title: "Final Exam",
          grade: 91
        },
        {
          student_id: @student.id,
          course_code: "CS920",
          semester: "Fall2026",
          assessment_title: "Midterm",
          grade: 150
        },
        {
          student_id: @student.id,
          course_code: "CS921",
          semester: "Fall2026",
          assessment_title: "Midterm",
          grade: 80
        }
      ]
    }

    assert_no_difference -> { Grade.count } do
      post api_v1_grades_path,
           params: payload,
           headers: { "Authorization" => "Bearer #{@instructor1_token}" },
           as: :json
    end

    assert_response :unprocessable_entity
    details = response.parsed_body["details"]
    assert_equal [ 1, 2 ], details.map { |d| d["index"] }
    # Verify index 0 (valid) was rolled back and existing Midterm remained 75.
    assert_nil @enrollment.grades.find_by(assessment_item: @final)
    assert_equal 75, @existing_grade.reload.value
  end
end
