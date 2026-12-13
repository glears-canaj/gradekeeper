module Api
  module V1
    class GradesController < BaseController
      before_action :require_api_instructor!

      def create
        raw_grades = params[:grades]
        entries = if raw_grades.is_a?(Array)
          raw_grades.map do |item|
            item.respond_to?(:permit) ? item.permit(:student_id, :course_code, :semester, :assessment_title, :grade).to_h : item
          end
        end

        result = GradeSubmission.new(instructor: current_api_user, entries: entries).call

        if result.success?
          render json: {
            saved_count: result.saved_grades.size,
            grades: result.saved_grades.map { |grade| serialize_grade(grade) }
          }, status: :ok
        else
          render_error(
            "Grade submission failed. No grades were saved.",
            status: :unprocessable_entity,
            details: result.errors
          )
        end
      end

      private

      def serialize_grade(grade)
        {
          id: grade.id,
          student_id: grade.enrollment.student_id,
          course_code: grade.enrollment.course.code,
          semester: grade.enrollment.course.semester,
          assessment_title: grade.assessment_item.title,
          grade: grade.value
        }
      end
    end
  end
end
