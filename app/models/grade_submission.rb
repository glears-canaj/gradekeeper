class GradeSubmission
  Result = Data.define(:success?, :saved_grades, :errors)

  def initialize(instructor:, entries:)
    @instructor = instructor
    @entries = entries
  end

  def call
    unless @entries.is_a?(Array) && @entries.any?
      return Result.new(
        success?: false,
        saved_grades: [],
        errors: [ { index: nil, errors: [ "grades must be a non-empty array" ] } ]
      )
    end

    saved = []
    entry_errors = []

    ActiveRecord::Base.transaction do
      @entries.each_with_index do |raw_entry, index|
        grade, errors = process_entry(raw_entry)
        if errors.any?
          entry_errors << { index: index, errors: errors }
        else
          saved << grade
        end
      end

      raise ActiveRecord::Rollback if entry_errors.any?
    end

    if entry_errors.any?
      Result.new(success?: false, saved_grades: [], errors: entry_errors)
    else
      Result.new(success?: true, saved_grades: saved, errors: [])
    end
  end

  private

  def process_entry(raw_entry)
    unless raw_entry.respond_to?(:[])
      return [ nil, [ "entry must be a JSON object" ] ]
    end

    entry = raw_entry.to_h.with_indifferent_access
    errors = []

    student = User.student.find_by(id: entry[:student_id])
    errors << "student not found" unless student

    semester = Semester.parse(entry[:semester])
    errors << "semester is invalid" unless semester

    course = if semester && entry[:course_code].present?
      @instructor.taught_courses.find_by(code: entry[:course_code].to_s.strip, semester: semester.code)
    end
    errors << "course not found or not taught by you for the given semester" unless course

    enrollment = if student && course
      Enrollment.find_by(student: student, course: course)
    end
    errors << "student is not enrolled in this course" if student && course && enrollment.nil?

    item = if course && entry[:assessment_title].present?
      course.assessment_items.find_by(title: entry[:assessment_title].to_s.strip)
    end
    errors << "assessment item not found for this course" if course && item.nil?

    return [ nil, errors ] if errors.any?

    grade = Grade.find_or_initialize_by(enrollment: enrollment, assessment_item: item)
    grade.value = entry[:grade]

    unless grade.save
      return [ nil, grade.errors.full_messages ]
    end

    [ grade, [] ]
  end
end
