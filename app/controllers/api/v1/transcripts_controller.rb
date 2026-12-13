module Api
  module V1
    class TranscriptsController < BaseController
      def show
        if params[:student_id].blank?
          return render_error("student_id is required.", status: :unprocessable_entity)
        end

        requested_id = params[:student_id].to_i

        if current_api_user.student? && requested_id != current_api_user.id
          return render_error("Students can only access their own transcript.", status: :forbidden)
        end

        student = User.student.find_by(id: requested_id)
        unless student
          return render_error("Student not found.", status: :not_found)
        end

        start_semester = parse_optional_semester(:start_semester)
        return if performed?

        end_semester = parse_optional_semester(:end_semester)
        return if performed?

        if start_semester && end_semester && start_semester > end_semester
          return render_error("start_semester cannot be after end_semester.", status: :unprocessable_entity)
        end

        payload = TranscriptBuilder.new(
          student: student,
          start_semester: start_semester,
          end_semester: end_semester
        ).call

        render json: payload, status: :ok
      end

      private

      def parse_optional_semester(param_name)
        raw = params[param_name]
        return nil if raw.blank?

        parsed = Semester.parse(raw)
        unless parsed
          render_error("#{param_name} must be a valid semester (e.g. Fall2026 or Fall 2026).", status: :unprocessable_entity)
          return nil
        end

        parsed
      end
    end
  end
end
