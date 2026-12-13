class GradesController < ApplicationController
  before_action :require_instructor
  before_action :set_course
  before_action :set_enrollment
  before_action :set_grade, only: %i[ edit update destroy ]

  def index
    @grades = @enrollment.grades.includes(:assessment_item).order("assessment_items.id ASC").references(:assessment_item)
    @summary = GradeCalculator.for(@enrollment)
    @ungraded_items = available_assessment_items
  end

  def new
    @available_items = available_assessment_items
    @grade = @enrollment.grades.build
  end

  def create
    @grade = @enrollment.grades.build(create_grade_params)
    if @grade.save
      redirect_to course_enrollment_grades_path(@course, @enrollment),
                  notice: "Grade for '#{@grade.assessment_item.title}' was recorded."
    else
      @available_items = available_assessment_items
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @grade.update(update_grade_params)
      redirect_to course_enrollment_grades_path(@course, @enrollment),
                  notice: "Grade for '#{@grade.assessment_item.title}' was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @grade.assessment_item.title
    @grade.destroy!
    redirect_to course_enrollment_grades_path(@course, @enrollment),
                notice: "Grade for '#{title}' was deleted.",
                status: :see_other
  end

  private

  def set_course
    @course = current_user.taught_courses.find_by(id: params[:course_id])
    return if @course

    redirect_to courses_path, alert: "Course not found or you do not have access to it."
  end

  def set_enrollment
    @enrollment = @course.enrollments.includes(:student).find_by(id: params[:enrollment_id])
    return if @enrollment

    redirect_to course_enrollments_path(@course), alert: "Student enrollment not found."
  end

  def set_grade
    @grade = @enrollment.grades.includes(:assessment_item).find_by(id: params[:id])
    return if @grade

    redirect_to course_enrollment_grades_path(@course, @enrollment), alert: "Grade not found."
  end

  def available_assessment_items
    @course.assessment_items
      .where.not(id: @enrollment.grades.select(:assessment_item_id))
      .order(:id)
  end

  def create_grade_params
    params.require(:grade).permit(:assessment_item_id, :value)
  end

  def update_grade_params
    params.require(:grade).permit(:value)
  end
end
