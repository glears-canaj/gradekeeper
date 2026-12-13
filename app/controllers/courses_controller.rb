class CoursesController < ApplicationController
  before_action :require_instructor
  before_action :set_course, only: %i[ show edit update destroy ]

  def index
    courses = current_user.taught_courses.includes(:enrollments, :assessment_items).to_a
    @courses = courses.sort_by do |course|
      sem = course.semester_object
      [ -sem.year, -Semester::TERMS.index(sem.term), course.code ]
    end
  end

  def show
    @assessment_items = @course.assessment_items.order(:id)
  end

  def new
    @course = current_user.taught_courses.build
  end

  def create
    @course = current_user.taught_courses.build(course_params)
    if @course.save
      redirect_to course_path(@course), notice: "Course #{@course.code} was created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @course.update(course_params)
      redirect_to course_path(@course), notice: "Course #{@course.code} was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    code = @course.code
    @course.destroy!
    redirect_to courses_path, notice: "Course #{code} was deleted.", status: :see_other
  end

  private

  def set_course
    @course = current_user.taught_courses.find_by(id: params[:id])
    return if @course

    redirect_to courses_path, alert: "Course not found or you do not have access to it."
  end

  def course_params
    params.require(:course).permit(:code, :name, :semester_term, :semester_year, :catalog_data)
  end
end
