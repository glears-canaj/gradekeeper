class InstructorDashboardController < ApplicationController
  before_action :require_instructor

  def show
    @course_count = current_user.taught_courses.count
    @student_count = User.student.count
  end
end
