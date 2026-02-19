module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json
        skip_before_action :verify_authenticity_token, raise: false

        def create
          user = User.new(sign_up_params)

          if user.save
            token = Warden::JWTAuth::UserEncoder.new.call(user, :user, nil).first

            response.set_header("Authorization", "Bearer #{token}") if token.present?
            render json: {
              success: true,
              message: "Account created successfully",
              data: {
                token: token,
                user: {
                  id:    user.id,
                  email: user.email,
                  name:  user.name,
                  role:  user.role
                }
              }
            }, status: :created
          else
            render json: {
              success: false,
              errors: user.errors.full_messages
            }, status: :unprocessable_entity
          end
        end

        private

        def sign_up_params
          params.require(:user).permit(:name, :email, :password, :password_confirmation)
        end
      end
    end
  end
end