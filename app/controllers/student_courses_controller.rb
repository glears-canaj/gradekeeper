class StudentCoursesController < ApplicationController
  before_action :require_student

  def show
    @enrollment = current_user.enrollments
      .includes(course: [ :instructor, :assessment_items ], grades: :assessment_item)
      .find_by(course_id: params[:course_id])

    unless @enrollment
      return redirect_to student_dashboard_path, alert: "You are not enrolled in that course."
    end

    @course = @enrollment.course
    @summary = GradeCalculator.for(@enrollment)
    @grades_by_item_id = @enrollment.grades.index_by(&:assessment_item_id)
    @assessment_items = @course.assessment_items.order(:id)
  end
end
