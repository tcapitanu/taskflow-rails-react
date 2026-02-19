class ApplicationController < ActionController::API
  include Pundit::Authorization

  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError,         with: :forbidden
  rescue_from ActiveRecord::RecordNotFound,        with: :not_found
  rescue_from ActionController::ParameterMissing,  with: :bad_request

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :email, :password, :password_confirmation])
    devise_parameter_sanitizer.permit(:sign_in, keys: [:email, :password])
  end

  private

  def forbidden(error)
    render json: { success: false, error: "You are not authorized to perform this action", details: error.message }, status: :forbidden
  end

  def not_found(error)
    render json: { success: false, error: "Resource not found", details: error.message }, status: :not_found
  end

  def bad_request(error)
    render json: { success: false, error: "Bad request", details: error.message }, status: :bad_request
  end
end