require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.prof@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.prof@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
  end

  test "instructor can update personal info without changing password" do
    sign_in_as(@instructor)
    get edit_profile_path
    assert_response :success

    patch profile_path, params: {
      user: { name: "Arben", surname: "Dervishi-K", email: "arben.new@unyt.edu.al", password: "", password_confirmation: "" }
    }
    assert_redirected_to instructor_dashboard_path
    @instructor.reload
    assert_equal "Dervishi-K", @instructor.surname
    assert_equal "arben.new@unyt.edu.al", @instructor.email
    assert @instructor.authenticate("Lecturer2026")
  end

  test "instructor can change password and invalid updates return 422" do
    sign_in_as(@instructor)
    patch profile_path, params: {
      user: { name: "Arben", surname: "Dervishi", email: @instructor.email, password: "weak", password_confirmation: "weak" }
    }
    assert_response :unprocessable_entity

    patch profile_path, params: {
      user: { name: "Arben", surname: "Dervishi", email: @instructor.email, password: "NewPass2026", password_confirmation: "NewPass2026" }
    }
    assert_redirected_to instructor_dashboard_path
    assert @instructor.reload.authenticate("NewPass2026")
  end

  test "student cannot access profile edit" do
    sign_in_as(@student)
    get edit_profile_path
    assert_redirected_to student_dashboard_path
  end
end
