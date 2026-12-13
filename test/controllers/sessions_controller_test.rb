require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.sess@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.sess@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )
  end

  test "login page renders with Not logged in header" do
    get new_session_path
    assert_response :success
    assert_includes response.body, "Not logged in."
  end

  test "instructor login redirects to instructor dashboard and updates header" do
    post session_path, params: { email: "ARBEN.SESS@UNYT.EDU.AL", password: "Password1" }
    assert_redirected_to instructor_dashboard_path
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Logged as instructor:"
    assert_includes response.body, "Arben Dervishi"
  end

  test "student login redirects to student dashboard and updates header" do
    post session_path, params: { email: @student.email, password: "Password1" }
    assert_redirected_to student_dashboard_path
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Logged as student:"
    assert_includes response.body, "Andi Marku"
  end

  test "invalid credentials redirect back to login with error" do
    post session_path, params: { email: @instructor.email, password: "WrongPassword1" }
    assert_redirected_to new_session_path
    assert_nil cookies[:session_id]
    follow_redirect!
    assert_includes response.body, "Invalid email or password."
  end

  test "logout redirects to welcome page and clears session" do
    sign_in_as(@instructor)
    delete session_path
    assert_redirected_to welcome_path
    assert_empty cookies[:session_id]
    follow_redirect!
    assert_includes response.body, "Not logged in."
  end
end
