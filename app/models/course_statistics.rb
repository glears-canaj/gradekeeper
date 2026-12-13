class CourseStatistics
  Result = Data.define(:course_code, :course_name, :semester, :count, :min, :max, :mean, :std_dev) do
    def to_h
      {
        course_code: course_code,
        course_name: course_name,
        semester: semester,
        count: count,
        min: min,
        max: max,
        mean: mean,
        std_dev: std_dev
      }
    end
  end

  def self.for(course)
    new(course).call
  end

  def initialize(course)
    @course = course
  end

  def call
    values = @course.grades.pluck(:value)
    count = values.size

    if count.zero?
      return Result.new(
        course_code: @course.code,
        course_name: @course.name,
        semester: @course.semester_display,
        count: 0,
        min: nil,
        max: nil,
        mean: nil,
        std_dev: nil
      )
    end

    mean = values.sum.to_f / count
    variance = values.sum { |v| (v - mean)**2 } / count
    std_dev = Math.sqrt(variance)

    Result.new(
      course_code: @course.code,
      course_name: @course.name,
      semester: @course.semester_display,
      count: count,
      min: values.min,
      max: values.max,
      mean: mean.round(2),
      std_dev: std_dev.round(2)
    )
  end
end
