module Api
  module V1
    class ProfilesController < BaseController
      def show
        render_success({
          id:         current_user.id,
          name:       current_user.name,
          email:      current_user.email,
          role:       current_user.role,
          projects:   current_user.projects.count,
          tasks:      current_user.assigned_tasks.count,
          created_at: current_user.created_at
        })
      end
    end
  end
end