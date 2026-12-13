class WelcomeController < ApplicationController
  allow_unauthenticated_access

  def index
    all_semesters = Course.distinct.pluck(:semester)
    @recent_semester_codes = Semester.recent_codes(all_semesters, limit: 5)
    @recent_semesters = @recent_semester_codes.map { |code| Semester.parse(code) }

    courses = Course.where(semester: @recent_semester_codes)
      .includes(:instructor, :enrollments)
      .to_a

    # Sort by semester descending, then course code ascending.
    @courses = courses.sort_by do |course|
      sem = course.semester_object
      [ -sem.year, -Semester::TERMS.index(sem.term), course.code ]
    end
  end
end
