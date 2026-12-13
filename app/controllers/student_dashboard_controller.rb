class StudentDashboardController < ApplicationController
  before_action :require_student

  def show
    enrollments = current_user.enrollments
      .includes(course: [ :instructor, :assessment_items ], grades: :assessment_item)
      .to_a

    @enrollments = enrollments.sort_by do |enrollment|
      sem = enrollment.course.semester_object
      [ -sem.year, -Semester::TERMS.index(sem.term), enrollment.course.code ]
    end
  end
end
