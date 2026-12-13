require "test_helper"

class UserTest < ActiveSupport::TestCase
  def build_user(overrides = {})
    User.new({
      name: "Alice",
      surname: "Smith",
      email: "alice.smith@example.com",
      role: "student",
      password: "Password1",
      password_confirmation: "Password1"
    }.merge(overrides))
  end

  test "valid user saves" do
    user = build_user
    assert user.valid?
    assert user.save
  end

  test "requires name, surname, email, and password on create" do
    user = User.new(role: "student")
    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
    assert_includes user.errors[:surname], "can't be blank"
    assert_includes user.errors[:email], "can't be blank"
    assert_includes user.errors[:password], "can't be blank"
  end

  test "enforces max 30 chars for name and surname and max 50 combined" do
    assert_not build_user(name: "a" * 31).valid?
    assert_not build_user(surname: "b" * 31).valid?
    assert build_user(name: "a" * 25, surname: "b" * 25).valid?

    too_long_combined = build_user(name: "a" * 26, surname: "b" * 25)
    assert_not too_long_combined.valid?
    assert_includes too_long_combined.errors[:base].join, "50"
  end

  test "validates email format requiring a domain with a dot" do
    assert_not build_user(email: "notanemail").valid?
    assert_not build_user(email: "alice@localhost").valid?
    assert_not build_user(email: "alice@").valid?
    assert build_user(email: "Alice.Smith@University.Edu").valid?
  end

  test "enforces case-insensitive email uniqueness across all roles" do
    build_user(email: "shared@example.com", role: "instructor").save!
    duplicate = build_user(email: "SHARED@example.com", role: "student")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "enforces password complexity rules" do
    assert_not build_user(password: "Short1a", password_confirmation: "Short1a").valid?
    assert_not build_user(password: "alllower1", password_confirmation: "alllower1").valid?
    assert_not build_user(password: "ALLUPPER1", password_confirmation: "ALLUPPER1").valid?
    assert_not build_user(password: "NoDigitsHere", password_confirmation: "NoDigitsHere").valid?
    assert build_user(password: "GoodPass1", password_confirmation: "GoodPass1").valid?
  end

  test "keeps existing password when updated with blank password" do
    user = build_user
    user.save!
    original_digest = user.password_digest

    loaded = User.find(user.id)
    assert loaded.update(name: "Alicia", password: "", password_confirmation: "")
    assert_equal original_digest, loaded.reload.password_digest
    assert loaded.authenticate("Password1")
  end

  test "rejects invalid role" do
    user = build_user(role: "admin")
    assert_not user.valid?
    assert user.errors[:role].any?
  end

  test "destroying a student removes dependent enrollments and grades" do
    instructor = build_user(email: "inst@example.com", role: "instructor")
    instructor.save!
    student = build_user(email: "stud@example.com", role: "student")
    student.save!

    course = Course.create!(instructor: instructor, code: "CS901", name: "Test Course", semester: "Fall2026")
    item = AssessmentItem.create!(course: course, title: "Midterm", weight: 0.5)
    enrollment = Enrollment.create!(student: student, course: course)
    Grade.create!(enrollment: enrollment, assessment_item: item, value: 90)

    assert_difference -> { Enrollment.count } => -1, -> { Grade.count } => -1 do
      student.destroy!
    end
  end
end
