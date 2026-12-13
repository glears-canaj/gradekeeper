require "test_helper"

class CourseTest < ActiveSupport::TestCase
  setup do
    @instructor = User.create!(
      name: "Arben", surname: "Dervishi", email: "arben.test@unyt.edu.al",
      role: "instructor", password: "Password1", password_confirmation: "Password1"
    )
    @student = User.create!(
      name: "Andi", surname: "Marku", email: "andi.test@unyt.edu.al",
      role: "student", password: "Password1", password_confirmation: "Password1"
    )
  end

  def build_course(overrides = {})
    Course.new({
      instructor: @instructor,
      code: "CS101",
      name: "Intro to Programming",
      semester: "Fall2026",
      catalog_data: "A foundational course."
    }.merge(overrides))
  end

  test "valid course saves and formats semester display" do
    course = build_course(semester: "Fall 2026")
    assert course.save
    assert_equal "Fall2026", course.semester
    assert_equal "Fall 2026", course.semester_display
  end

  test "validates code presence, length 5..6, and uniqueness" do
    assert_not build_course(code: "").valid?
    assert_not build_course(code: "CS10").valid?
    assert_not build_course(code: "CS10101").valid?
    assert build_course(code: "CS101").valid?
    assert build_course(code: "CS1010").valid?

    build_course(code: "CS101").save!
    assert_not build_course(code: "CS101").valid?
  end

  test "validates name, semester, and catalog_data lengths and semester format" do
    assert_not build_course(name: "").valid?
    assert_not build_course(name: "x" * 51).valid?
    assert_not build_course(semester: "").valid?
    assert_not build_course(semester: "Autumn2026").valid?
    assert_not build_course(semester: "Summer20261").valid?
    assert build_course(catalog_data: nil).valid?
    assert build_course(catalog_data: "x" * 500).valid?
    assert_not build_course(catalog_data: "x" * 501).valid?
  end

  test "requires instructor to have instructor role" do
    course = build_course(instructor: @student)
    assert_not course.valid?
    assert_includes course.errors[:instructor], "must have instructor role"
  end

  test "destroying a course removes enrollments, assessment items, and grades" do
    course = build_course
    course.save!
    item = AssessmentItem.create!(course: course, title: "Final", weight: 1.0)
    enrollment = Enrollment.create!(student: @student, course: course)
    Grade.create!(enrollment: enrollment, assessment_item: item, value: 88)

    assert_difference -> { Enrollment.count } => -1,
                      -> { AssessmentItem.count } => -1,
                      -> { Grade.count } => -1 do
      course.destroy!
    end
  end
end
