require "test_helper"

class SemesterTest < ActiveSupport::TestCase
  test "parses compact and spaced formats case-insensitively" do
    s1 = Semester.parse("Fall2026")
    s2 = Semester.parse("fall 2026")
    s3 = Semester.parse("  SPRING   2025 ")

    assert_equal "Fall2026", s1.code
    assert_equal "Fall 2026", s1.display
    assert_equal s1, s2
    assert_equal "Spring2025", s3.code
  end

  test "returns nil for invalid semester strings" do
    assert_nil Semester.parse(nil)
    assert_nil Semester.parse("")
    assert_nil Semester.parse("Autumn2026")
    assert_nil Semester.parse("Fall26")
    assert_nil Semester.parse("2026Fall")
    assert_not Semester.valid?("Invalid")
  end

  test "orders semesters chronologically within and across years" do
    semesters = %w[Fall2026 Winter2026 Summer2025 Spring2026 Summer2026 Fall2025]
      .map { |s| Semester.parse(s) }

    assert_equal %w[Summer2025 Fall2025 Winter2026 Spring2026 Summer2026 Fall2026],
                 semesters.sort.map(&:code)
  end

  test "current maps dates to the expected term" do
    assert_equal "Winter2026", Semester.current(Date.new(2026, 2, 15)).code
    assert_equal "Spring2026", Semester.current(Date.new(2026, 5, 1)).code
    assert_equal "Summer2026", Semester.current(Date.new(2026, 7, 20)).code
    assert_equal "Fall2026", Semester.current(Date.new(2026, 12, 12)).code
  end

  test "recent_codes returns up to five most recent semesters not later than current" do
    codes = %w[Spring2025 Summer2025 Fall2025 Winter2026 Spring2026 Summer2026 Fall2026 Winter2027]
    recent = Semester.recent_codes(codes, limit: 5, up_to: Semester.parse("Fall2026"))

    assert_equal %w[Fall2026 Summer2026 Spring2026 Winter2026 Fall2025], recent
  end
end
