module Api
  module V1
    class SessionsController < BaseController
      skip_before_action :authenticate_api_user!, only: :create
      rate_limit to: 10, within: 3.minutes, only: :create,
                 with: -> { render_error("Too many login attempts. Please try again later.", status: :too_many_requests) }

      def create
        user = User.authenticate_by(email: params[:email], password: params[:password])
        unless user
          return render_error("Invalid email or password.", status: :unauthorized)
        end

        token = user.generate_token_for(:api_session)
        render json: {
          token: token,
          expires_in: 24.hours.to_i,
          user: {
            id: user.id,
            email: user.email,
            name: user.name,
            surname: user.surname,
            role: user.role
          }
        }, status: :ok
      end
    end
  end
end
