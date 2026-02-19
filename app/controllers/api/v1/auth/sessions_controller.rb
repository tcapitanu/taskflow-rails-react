module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json

        private

        def jwt_token_for(resource)
          request.env["warden-jwt_auth.token"].presence ||
            Warden::JWTAuth::UserEncoder.new.call(resource, :user, nil).first
        end

        def respond_with(resource, _opts = {})
          token = jwt_token_for(resource)
          response.set_header("Authorization", "Bearer #{token}") if token.present?

          render json: {
            success: true,
            message: "Logged in successfully",
            data: {
              token: token,
              user: {
                id:    resource.id,
                email: resource.email,
                name:  resource.name,
                role:  resource.role
              }
            }
          }, status: :ok
        end

        def respond_to_on_destroy
          render json: {
            success: true,
            message: "Logged out successfully"
          }, status: :ok
        end
      end
    end
  end
end