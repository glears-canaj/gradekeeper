require "test_helper"

class GradesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor1 = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.grc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @instructor2 = User.create!(
      name: "Mirela", surname: "Shehu", email: "mirela.grc@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.grc@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @course = Course.create!(
      instructor: @instructor1, code: "CS720", name: "AI", semester: "Fall2026"
    )
    @other_course = Course.create!(
      instructor: @instructor2, code: "CS721", name: "ML", semester: "Fall2026"
    )
    @enrollment = Enrollment.create!(student: @student, course: @course)
    @item = AssessmentItem.create!(course: @course, title: "Midterm", weight: 0.4)
    @other_item = AssessmentItem.create!(course: @other_course, title: "Midterm", weight: 0.4)
  end

  test "owning instructor can list, create, update, and delete grades" do
    sign_in_as(@instructor1)

    get course_enrollment_grades_path(@course, @enrollment)
    assert_response :success
    assert_includes response.body, "Not graded"

    assert_difference -> { @enrollment.grades.count }, 1 do
      post course_enrollment_grades_path(@course, @enrollment), params: {
        grade: { assessment_item_id: @item.id, value: 85 }
      }
    end
    assert_redirected_to course_enrollment_grades_path(@course, @enrollment)

    grade = @enrollment.grades.find_by!(assessment_item: @item)

    patch course_enrollment_grade_path(@course, @enrollment, grade), params: {
      grade: { value: 92 }
    }
    assert_redirected_to course_enrollment_grades_path(@course, @enrollment)
    assert_equal 92, grade.reload.value

    assert_difference -> { @enrollment.grades.count }, -1 do
      delete course_enrollment_grade_path(@course, @enrollment, grade)
    end
    assert_redirected_to course_enrollment_grades_path(@course, @enrollment)
  end

  test "rejects out-of-range grades and cross-course assessment items" do
    sign_in_as(@instructor1)

    post course_enrollment_grades_path(@course, @enrollment), params: {
      grade: { assessment_item_id: @item.id, value: 125 }
    }
    assert_response :unprocessable_entity

    post course_enrollment_grades_path(@course, @enrollment), params: {
      grade: { assessment_item_id: @other_item.id, value: 80 }
    }
    assert_response :unprocessable_entity
  end

  test "other instructor and student cannot access grades controller" do
    sign_in_as(@instructor2)
    get course_enrollment_grades_path(@course, @enrollment)
    assert_redirected_to courses_path

    sign_in_as(@student)
    get course_enrollment_grades_path(@course, @enrollment)
    assert_redirected_to student_dashboard_path
  end
end
