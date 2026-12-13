class StudentsController < ApplicationController
  before_action :require_instructor
  before_action :set_student, only: %i[ show edit update destroy ]

  def index
    @students = User.student.order(:surname, :name)
  end

  def show
    @enrollments = @student.enrollments.includes(:course)
  end

  def new
    @student = User.new(role: "student")
  end

  def create
    @student = User.new(student_params)
    @student.role = "student"

    if @student.save
      redirect_to students_path, notice: "Student #{@student.full_name} was created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @student.update(student_params)
      redirect_to student_path(@student), notice: "Student #{@student.full_name} was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @student.full_name
    @student.destroy!
    redirect_to students_path, notice: "Student #{name} was deleted.", status: :see_other
  end

  private

  def set_student
    @student = User.student.find_by(id: params[:id])
    return if @student

    redirect_to students_path, alert: "Student not found."
  end

  def student_params
    params.require(:user).permit(:name, :surname, :email, :password, :password_confirmation)
  end
end
