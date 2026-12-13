require "test_helper"

class StudentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.stud@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.stud@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
  end

  test "instructor can perform full CRUD on students" do
    sign_in_as(@instructor)

    get students_path
    assert_response :success
    assert_includes response.body, "Andi Marku"

    assert_difference -> { User.student.count }, 1 do
      post students_path, params: {
        user: {
          name: "Besa", surname: "Leka", email: "besa.crud@unyt.edu.al",
          password: "Student2026", password_confirmation: "Student2026"
        }
      }
    end
    created = User.find_by!(email: "besa.crud@unyt.edu.al")
    assert created.student?
    assert_redirected_to students_path

    get student_path(created)
    assert_response :success

    patch student_path(created), params: {
      user: { name: "Besa", surname: "Leka-M", email: created.email, password: "", password_confirmation: "" }
    }
    assert_redirected_to student_path(created)
    assert_equal "Leka-M", created.reload.surname
    assert created.authenticate("Student2026")

    assert_difference -> { User.student.count }, -1 do
      delete student_path(created)
    end
    assert_redirected_to students_path
  end

  test "cannot access an instructor via students controller" do
    sign_in_as(@instructor)
    get student_path(@instructor)
    assert_redirected_to students_path
    assert_equal "Student not found.", flash[:alert]
  end

  test "student cannot access students index" do
    sign_in_as(@student)
    get students_path
    assert_redirected_to student_dashboard_path
  end
end
