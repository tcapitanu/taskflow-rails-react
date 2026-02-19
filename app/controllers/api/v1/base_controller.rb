module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_user!

      private

      def render_success(data, status: :ok, meta: nil)
        response = { success: true, data: data }
        response[:meta] = meta if meta.present?
        render json: response, status: status
      end

      def render_error(message, status: :unprocessable_entity, details: nil)
        response = { success: false, error: message }
        response[:details] = details if details.present?
        render json: response, status: status
      end

      def render_errors(messages, status: :unprocessable_entity)
        render json: {
          success: false,
          errors: Array(messages)
        }, status: status
      end

      def pagination_meta(collection)
        {
          current_page: collection.current_page,
          total_pages:  collection.total_pages,
          total_count:  collection.total_count,
          per_page:     collection.limit_value
        }
      end
    end
  end
end