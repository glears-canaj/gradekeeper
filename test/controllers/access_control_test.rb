require "test_helper"

class AccessControlTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.ac@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.ac@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.ac@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )
    @course = Course.create!(
      instructor: @instructor1, code: "CS403X", name: "Web Apps", semester: "Fall2026"
    )
    Enrollment.create!(student: @student, course: @course)
  end

  test "unauthenticated users are redirected to login for protected pages" do
    get instructor_dashboard_path
    assert_redirected_to new_session_path

    get student_dashboard_path
    assert_redirected_to new_session_path

    get course_enrollments_path(@course)
    assert_redirected_to new_session_path
  end

  test "student cannot access instructor dashboard or course roster" do
    sign_in_as(@student)

    get instructor_dashboard_path
    assert_redirected_to student_dashboard_path
    assert_equal "Only instructors can access that page.", flash[:alert]

    get course_enrollments_path(@course)
    assert_redirected_to student_dashboard_path
    assert_equal "Only instructors can access that page.", flash[:alert]
  end

  test "instructor cannot access student dashboard" do
    sign_in_as(@instructor1)

    get student_dashboard_path
    assert_redirected_to instructor_dashboard_path
    assert_equal "Only students can access that page.", flash[:alert]
  end

  test "only owning instructor can view a course roster" do
    sign_in_as(@instructor2)
    get course_enrollments_path(@course)
    assert_redirected_to instructor_dashboard_path
    assert_includes flash[:alert], "do not have access"

    sign_in_as(@instructor1)
    get course_enrollments_path(@course)
    assert_response :success
    assert_includes response.body, @student.full_name
  end
end
