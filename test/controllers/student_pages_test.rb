require "test_helper"

class StudentPagesTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.sp@unyt.edu.al",
      role: "instructor", password: "Lecturer2026", password_confirmation: "Lecturer2026"
    )
    @student1 = User.create!(
      name: "Andi", surname: "Marku", email: "andi.sp@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @student2 = User.create!(
      name: "Besa", surname: "Leka", email: "besa.sp@unyt.edu.al",
      role: "student", password: "Student2026", password_confirmation: "Student2026"
    )
    @enrolled_course = Course.create!(
      instructor: @instructor, code: "CS801", name: "Web Engineering", semester: "Fall2026"
    )
    @other_course = Course.create!(
      instructor: @instructor, code: "CS802", name: "Graphics", semester: "Fall2026"
    )

    @midterm = AssessmentItem.create!(course: @enrolled_course, title: "Midterm", weight: 0.4)
    @final = AssessmentItem.create!(course: @enrolled_course, title: "Final Exam", weight: 0.6)

    @enrollment1 = Enrollment.create!(student: @student1, course: @enrolled_course)
    @enrollment2 = Enrollment.create!(student: @student2, course: @enrolled_course)
    Enrollment.create!(student: @student2, course: @other_course)

    Grade.create!(enrollment: @enrollment1, assessment_item: @midterm, value: 85)
    Grade.create!(enrollment: @enrollment2, assessment_item: @midterm, value: 99)
  end

  test "student sees enrolled courses with overall grades and individual grades read-only" do
    sign_in_as(@student1)

    get student_dashboard_path
    assert_response :success
    assert_includes response.body, "CS801"
    assert_includes response.body, "85.0 (provisional, 40.0% graded)"
    assert_not_includes response.body, "CS802"

    get student_course_path(@enrolled_course)
    assert_response :success
    assert_includes response.body, "Midterm"
    assert_includes response.body, "85"
    assert_includes response.body, "Final Exam"
    assert_includes response.body, "Not graded yet"
    assert_not_includes response.body, "Besa Leka"
    assert_not_includes response.body, "99"
  end

  test "student cannot view a course they are not enrolled in" do
    sign_in_as(@student1)

    get student_course_path(@other_course)
    assert_redirected_to student_dashboard_path
    assert_equal "You are not enrolled in that course.", flash[:alert]
  end

  test "instructor and unauthenticated users cannot access student course page" do
    get student_course_path(@enrolled_course)
    assert_redirected_to new_session_path

    sign_in_as(@instructor)
    get student_course_path(@enrolled_course)
    assert_redirected_to instructor_dashboard_path
  end
end
