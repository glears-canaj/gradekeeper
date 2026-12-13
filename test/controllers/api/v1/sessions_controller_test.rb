require "test_helper"

class Api::V1::SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.apisess@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
  end

  test "returns bearer token on valid credentials and invalidates it after password change" do
    post api_v1_sessions_path,
         params: { email: @instructor.email, password: "Lecturer2026" },
         as: :json
    assert_response :ok

    body = response.parsed_body
    token = body["token"]
    assert token.present?
    assert_equal "instructor", body.dig("user", "role")

    # Token works before password change.
    get api_v1_students_path, headers: { "Authorization" => "Bearer #{token}" }
    assert_response :ok

    # Changing password invalidates the token.
    @instructor.update!(password: "NewLecturer2026", password_confirmation: "NewLecturer2026")
    get api_v1_students_path, headers: { "Authorization" => "Bearer #{token}" }
    assert_response :unauthorized
    assert response.parsed_body["error"].present?
  end

  test "returns 401 on invalid credentials" do
    post api_v1_sessions_path,
         params: { email: @instructor.email, password: "WrongPassword1" },
         as: :json
    assert_response :unauthorized
    assert_equal "Invalid email or password.", response.parsed_body["error"]
  end
end
