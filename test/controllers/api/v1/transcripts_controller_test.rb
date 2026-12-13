require "test_helper"

class Api::V1::TranscriptsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.apitr@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student1 = User.create!(
      name: "Andi", surname: "Marku", email: "andi.apitr@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @student2 = User.create!(
      name: "Besa", surname: "Leka", email: "besa.apitr@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )

    @c_fall25 = Course.create!(instructor: @instructor, code: "CS910", name: "Old", semester: "Fall2025")
    @c_spring26 = Course.create!(instructor: @instructor, code: "CS911", name: "Mid", semester: "Spring2026")
    @c_fall26 = Course.create!(instructor: @instructor, code: "CS912", name: "New", semester: "Fall2026")

    [ @c_fall25, @c_spring26, @c_fall26 ].each do |course|
      item = AssessmentItem.create!(course: course, title: "Final", weight: 1.0)
      enrollment = Enrollment.create!(student: @student1, course: course)
      Grade.create!(enrollment: enrollment, assessment_item: item, value: 85)
    end

    @instructor_token = @instructor.generate_token_for(:api_session)
    @student1_token = @student1.generate_token_for(:api_session)
  end

  test "requires authentication" do
    get api_v1_transcript_path, params: { student_id: @student1.id }
    assert_response :unauthorized
  end

  test "instructor can fetch any student transcript in chronological order with semester filters" do
    get api_v1_transcript_path,
        params: { student_id: @student1.id },
        headers: { "Authorization" => "Bearer #{@instructor_token}" }
    assert_response :ok

    semesters = response.parsed_body["semesters"]
    assert_equal %w[Fall2025 Spring2026 Fall2026], semesters.map { |s| s["semester"] }
    assert_equal 85.0, semesters.first["courses"].first["overall_grade"]

    # Accepts both compact and spaced semester formats.
    get api_v1_transcript_path,
        params: { student_id: @student1.id, start_semester: "Spring 2026", end_semester: "Fall2026" },
        headers: { "Authorization" => "Bearer #{@instructor_token}" }
    assert_response :ok
    assert_equal %w[Spring2026 Fall2026], response.parsed_body["semesters"].map { |s| s["semester"] }
  end

  test "student can fetch own transcript but gets 403 for another student" do
    get api_v1_transcript_path,
        params: { student_id: @student1.id },
        headers: { "Authorization" => "Bearer #{@student1_token}" }
    assert_response :ok

    get api_v1_transcript_path,
        params: { student_id: @student2.id },
        headers: { "Authorization" => "Bearer #{@student1_token}" }
    assert_response :forbidden
  end

  test "returns 422 for missing student_id or invalid semester range and 404 for unknown student" do
    headers = { "Authorization" => "Bearer #{@instructor_token}" }

    get api_v1_transcript_path, headers: headers
    assert_response :unprocessable_entity

    get api_v1_transcript_path, params: { student_id: 999999 }, headers: headers
    assert_response :not_found

    get api_v1_transcript_path, params: { student_id: @student1.id, start_semester: "Invalid" }, headers: headers
    assert_response :unprocessable_entity

    get api_v1_transcript_path,
        params: { student_id: @student1.id, start_semester: "Fall2026", end_semester: "Spring2026" },
        headers: headers
    assert_response :unprocessable_entity
  end
end
