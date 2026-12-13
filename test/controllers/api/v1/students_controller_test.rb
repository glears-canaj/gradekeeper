require "test_helper"

class Api::V1::StudentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.apist@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.apist@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @instructor_token = @instructor.generate_token_for(:api_session)
    @student_token = @student.generate_token_for(:api_session)
  end

  test "requires instructor authentication" do
    get api_v1_students_path
    assert_response :unauthorized

    get api_v1_students_path, headers: { "Authorization" => "Bearer #{@student_token}" }
    assert_response :forbidden
  end

  test "instructor can perform full ICRUD on students" do
    headers = { "Authorization" => "Bearer #{@instructor_token}" }

    # Index
    get api_v1_students_path, headers: headers
    assert_response :ok
    assert_includes response.parsed_body["students"].map { |s| s["email"] }, @student.email

    # Create
    assert_difference -> { User.student.count }, 1 do
      post api_v1_students_path,
           params: {
             student: {
               name: "Besa", surname: "Leka", email: "besa.apist@unyt.edu.al",
               password: "Student2026", password_confirmation: "Student2026"
             }
           },
           headers: headers,
           as: :json
    end
    assert_response :created
    created_id = response.parsed_body.dig("student", "id")

    # Show
    get api_v1_student_path(created_id), headers: headers
    assert_response :ok
    assert_equal "Besa", response.parsed_body.dig("student", "name")

    # Show returns 404 for instructor ID
    get api_v1_student_path(@instructor.id), headers: headers
    assert_response :not_found

    # Update (keeping password when omitted)
    patch api_v1_student_path(created_id),
          params: { student: { surname: "Leka-Updated" } },
          headers: headers,
          as: :json
    assert_response :ok
    assert_equal "Leka-Updated", User.find(created_id).surname

    # Invalid create returns 422
    post api_v1_students_path,
         params: { student: { name: "", surname: "", email: "bad", password: "123" } },
         headers: headers,
         as: :json
    assert_response :unprocessable_entity
    assert response.parsed_body["details"].any?

    # Destroy
    assert_difference -> { User.student.count }, -1 do
      delete api_v1_student_path(created_id), headers: headers
    end
    assert_response :no_content
  end
end
