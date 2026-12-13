require "test_helper"

class WelcomeControllerTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.welc@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.welc@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )

    # 6 past/current semesters plus 1 future semester relative to Fall 2026.
    @oldest = Course.create!(instructor: @instructor, code: "OLD101", name: "Old Course", semester: "Summer2025")
    @c1 = Course.create!(instructor: @instructor, code: "CS101", name: "Course 1", semester: "Fall2025")
    @c2 = Course.create!(instructor: @instructor, code: "CS102", name: "Course 2", semester: "Winter2026")
    @c3 = Course.create!(instructor: @instructor, code: "CS103", name: "Course 3", semester: "Spring2026")
    @c4 = Course.create!(instructor: @instructor, code: "CS104", name: "Course 4", semester: "Summer2026")
    @c5 = Course.create!(instructor: @instructor, code: "CS105", name: "Course 5", semester: "Fall2026")
    @future = Course.create!(instructor: @instructor, code: "FUT999", name: "Future Course", semester: "Winter2027")

    Enrollment.create!(student: @student, course: @c5)
  end

  test "root and /welcome are public and list only the last five semesters" do
    get root_path
    assert_response :success
    assert_includes response.body, "Not logged in."

    get welcome_path
    assert_response :success

    [ @c1, @c2, @c3, @c4, @c5 ].each do |course|
      assert_includes response.body, course.code
    end
    assert_not_includes response.body, @oldest.code
    assert_not_includes response.body, @future.code
    assert_includes response.body, course_enrollments_path(@c5)
    assert_includes response.body, course_statistics_path(@c5)
    assert_includes response.body, "semester-filter"
    assert_includes response.body, "course-statistics"
    assert_includes response.body, "All Semesters"
  end
end
