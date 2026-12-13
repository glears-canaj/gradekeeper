class AssessmentItemsController < ApplicationController
  before_action :require_instructor
  before_action :set_course
  before_action :set_assessment_item, only: %i[ edit update destroy ]

  def new
    @assessment_item = @course.assessment_items.build
  end

  def create
    @assessment_item = @course.assessment_items.build(assessment_item_params)
    if @assessment_item.save
      redirect_to course_path(@course), notice: "Assessment item '#{@assessment_item.title}' was added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @assessment_item.update(assessment_item_params)
      redirect_to course_path(@course), notice: "Assessment item '#{@assessment_item.title}' was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @assessment_item.title
    @assessment_item.destroy!
    redirect_to course_path(@course), notice: "Assessment item '#{title}' was deleted.", status: :see_other
  end

  private

  def set_course
    @course = current_user.taught_courses.find_by(id: params[:course_id])
    return if @course

    redirect_to courses_path, alert: "Course not found or you do not have access to it."
  end

  def set_assessment_item
    @assessment_item = @course.assessment_items.find_by(id: params[:id])
    return if @assessment_item

    redirect_to course_path(@course), alert: "Assessment item not found."
  end

  def assessment_item_params
    params.require(:assessment_item).permit(:title, :weight)
  end
end
