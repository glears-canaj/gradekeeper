require "test_helper"

class CoursesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.crs@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.crs@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.crs@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @own_course = Course.create!(
      instructor: @instructor1, code: "CS501", name: "Own Course", semester: "Fall2026"
    )
    @other_course = Course.create!(
      instructor: @instructor2, code: "CS502", name: "Other Course", semester: "Fall2026"
    )
  end

  test "instructor sees only own courses and can CRUD them" do
    sign_in_as(@instructor1)

    get courses_path
    assert_response :success
    assert_includes response.body, "CS501"
    assert_not_includes response.body, "CS502"

    assert_difference -> { Course.count }, 1 do
      post courses_path, params: {
        course: {
          code: "CS503", name: "Security", semester_term: "Spring", semester_year: "2026",
          catalog_data: "Intro to security."
        }
      }
    end
    created = Course.find_by!(code: "CS503")
    assert_equal "Spring2026", created.semester
    assert_equal @instructor1, created.instructor
    assert_redirected_to course_path(created)

    patch course_path(created), params: {
      course: { code: "CS503", name: "Network Security", semester_term: "Fall", semester_year: "2026" }
    }
    assert_redirected_to course_path(created)
    assert_equal "Network Security", created.reload.name
    assert_equal "Fall2026", created.semester

    assert_difference -> { Course.count }, -1 do
      delete course_path(created)
    end
    assert_redirected_to courses_path
  end

  test "instructor cannot view, edit, or delete another instructor's course" do
    sign_in_as(@instructor1)

    get course_path(@other_course)
    assert_redirected_to courses_path

    get edit_course_path(@other_course)
    assert_redirected_to courses_path

    assert_no_difference -> { Course.count } do
      delete course_path(@other_course)
    end
    assert_redirected_to courses_path
  end

  test "student cannot access courses" do
    sign_in_as(@student)
    get courses_path
    assert_redirected_to student_dashboard_path
  end
end
