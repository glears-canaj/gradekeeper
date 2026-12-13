class EnrollmentsController < ApplicationController
  before_action :require_instructor
  before_action :set_course

  def index
    @enrollments = @course.enrollments
      .includes(:student, grades: :assessment_item)
      .order("users.surname ASC, users.name ASC")
      .references(:student)
    @available_students = User.student
      .where.not(id: @course.enrollments.select(:student_id))
      .order(:surname, :name)
  end

  def create
    student = User.student.find_by(id: params[:student_id])
    unless student
      return redirect_to course_enrollments_path(@course), alert: "Please select a valid student."
    end

    enrollment = @course.enrollments.build(student: student)
    if enrollment.save
      redirect_to course_enrollments_path(@course),
                  notice: "#{student.full_name} was added to #{@course.code}."
    else
      redirect_to course_enrollments_path(@course),
                  alert: enrollment.errors.full_messages.to_sentence
    end
  end

  def destroy
    enrollment = @course.enrollments.find_by(id: params[:id])
    unless enrollment
      return redirect_to course_enrollments_path(@course), alert: "Enrollment not found."
    end

    student_name = enrollment.student.full_name
    enrollment.destroy!
    redirect_to course_enrollments_path(@course),
                notice: "#{student_name} was removed from #{@course.code}.",
                status: :see_other
  end

  private

  def set_course
    @course = current_user.taught_courses.find_by(id: params[:course_id])
    return if @course

    redirect_to instructor_dashboard_path, alert: "Course not found or you do not have access to its roster."
  end
end
