module Api
  module V1
    class BaseController < ActionController::API
      include ActionController::HttpAuthentication::Token::ControllerMethods

      before_action :authenticate_api_user!

      rescue_from ActionController::ParameterMissing do |e|
        render_error(e.message, status: :unprocessable_entity)
      end

      private

      attr_reader :current_api_user

      def authenticate_api_user!
        user = authenticate_with_http_token do |token, _options|
          User.find_by_token_for(:api_session, token)
        end

        if user
          @current_api_user = user
        else
          render_error("Authentication required or token invalid.", status: :unauthorized)
        end
      end

      def require_api_instructor!
        return if current_api_user&.instructor?

        render_error("Instructor role required.", status: :forbidden)
      end

      def render_error(message, status:, details: nil)
        payload = { error: message }
        payload[:details] = details if details.present?
        render json: payload, status: status
      end
    end
  end
end
