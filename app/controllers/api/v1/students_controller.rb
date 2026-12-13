module Api
  module V1
    class StudentsController < BaseController
      before_action :require_api_instructor!
      before_action :set_student, only: %i[ show update destroy ]

      def index
        students = User.student.order(:surname, :name)
        render json: { students: students.map { |s| serialize_student(s) } }, status: :ok
      end

      def show
        render json: { student: serialize_student(@student) }, status: :ok
      end

      def create
        student = User.new(student_params)
        student.role = "student"

        if student.save
          render json: { student: serialize_student(student) }, status: :created
        else
          render_error("Validation failed.", status: :unprocessable_entity, details: student.errors.full_messages)
        end
      end

      def update
        if @student.update(student_params)
          render json: { student: serialize_student(@student) }, status: :ok
        else
          render_error("Validation failed.", status: :unprocessable_entity, details: @student.errors.full_messages)
        end
      end

      def destroy
        @student.destroy!
        head :no_content
      end

      private

      def set_student
        @student = User.student.find_by(id: params[:id])
        return if @student

        render_error("Student not found.", status: :not_found)
      end

      def student_params
        source = params[:student].is_a?(ActionController::Parameters) ? params.require(:student) : params
        source.permit(:name, :surname, :email, :password, :password_confirmation)
      end

      def serialize_student(student)
        {
          id: student.id,
          name: student.name,
          surname: student.surname,
          email: student.email,
          role: student.role
        }
      end
    end
  end
end
