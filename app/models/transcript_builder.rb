class TranscriptBuilder
  def initialize(student:, start_semester: nil, end_semester: nil)
    @student = student
    @start_semester = start_semester
    @end_semester = end_semester
  end

  def call
    enrollments = @student.enrollments
      .includes(course: :assessment_items, grades: :assessment_item)
      .to_a

    filtered = enrollments.select do |enrollment|
      sem = enrollment.course.semester_object
      next false unless sem
      next false if @start_semester && sem < @start_semester
      next false if @end_semester && sem > @end_semester

      true
    end

    grouped = filtered.group_by { |enrollment| enrollment.course.semester_object }

    semesters_payload = grouped.keys.sort.map do |semester|
      semester_enrollments = grouped[semester].sort_by { |e| e.course.code }

      {
        semester: semester.code,
        semester_display: semester.display,
        courses: semester_enrollments.map { |enrollment| format_course(enrollment) }
      }
    end

    {
      student: {
        id: @student.id,
        name: @student.name,
        surname: @student.surname,
        email: @student.email
      },
      semesters: semesters_payload
    }
  end

  private

  def format_course(enrollment)
    course = enrollment.course
    summary = GradeCalculator.for(enrollment)
    grades_by_item = enrollment.grades.index_by(&:assessment_item_id)

    grades_list = course.assessment_items.sort_by(&:id).map do |item|
      {
        assessment_title: item.title,
        weight: item.weight,
        grade: grades_by_item[item.id]&.value
      }
    end

    {
      code: course.code,
      name: course.name,
      overall_grade: summary.overall,
      overall_status: summary.status.to_s,
      graded_percentage: summary.graded_percentage,
      overall_display: summary.display,
      grades: grades_list
    }
  end
end
