require "test_helper"

class EnrollmentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.enrc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.enrc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student1 = User.create!(
      name: "Andi", surname: "Marku", email: "andi.enrc@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @student2 = User.create!(
      name: "Besa", surname: "Leka", email: "besa.enrc@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @course = Course.create!(
      instructor: @instructor1, code: "CS710", name: "Systems", semester: "Fall2026"
    )
  end

  test "owning instructor can list, add, and remove students" do
    sign_in_as(@instructor1)

    assert_difference -> { @course.enrollments.count }, 1 do
      post course_enrollments_path(@course), params: { student_id: @student1.id }
    end
    assert_redirected_to course_enrollments_path(@course)

    # Duplicate enrollment is rejected.
    assert_no_difference -> { @course.enrollments.count } do
      post course_enrollments_path(@course), params: { student_id: @student1.id }
    end
    assert_redirected_to course_enrollments_path(@course)
    assert_includes flash[:alert], "already enrolled"

    enrollment = @course.enrollments.find_by!(student: @student1)
    get course_enrollments_path(@course)
    assert_response :success
    assert_includes response.body, "Andi Marku"
    assert_includes response.body, course_enrollment_grades_path(@course, enrollment)

    assert_difference -> { @course.enrollments.count }, -1 do
      delete course_enrollment_path(@course, enrollment)
    end
    assert_redirected_to course_enrollments_path(@course)
  end

  test "other instructor and student cannot modify enrollments" do
    sign_in_as(@instructor2)
    assert_no_difference -> { @course.enrollments.count } do
      post course_enrollments_path(@course), params: { student_id: @student2.id }
    end
    assert_redirected_to instructor_dashboard_path

    sign_in_as(@student1)
    assert_no_difference -> { @course.enrollments.count } do
      post course_enrollments_path(@course), params: { student_id: @student2.id }
    end
    assert_redirected_to student_dashboard_path
  end
end
