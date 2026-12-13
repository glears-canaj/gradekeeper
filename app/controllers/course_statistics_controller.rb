class CourseStatisticsController < ApplicationController
  allow_unauthenticated_access

  def show
    course = Course.find_by(id: params[:course_id])
    unless course
      return render json: { error: "Course not found." }, status: :not_found
    end

    render json: CourseStatistics.for(course).to_h, status: :ok
  end
end
