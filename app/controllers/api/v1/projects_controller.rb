module Api
  module V1
    class ProjectsController < BaseController
      before_action :set_project, only: [:show, :update, :destroy, :activities, :invite]

      # GET /api/v1/projects
      def index
        projects = current_user.projects.active.includes(:owner, :members).recent
        render_success(projects.map { |p| project_json(p) })
      end

      # GET /api/v1/projects/:id
      def show
        render_success(project_json(@project, detailed: true))
      end

      # POST /api/v1/projects
      def create
        result = Projects::CreateProjectService.call(
          owner:  current_user,
          params: project_params
        )

        if result.success?
          render_success(project_json(result.value), status: :created)
        else
          render_errors(result.errors)
        end
      end

      # PATCH /api/v1/projects/:id
      def update
        authorize @project, :update?

        if @project.update(project_params)
          render_success(project_json(@project))
        else
          render_errors(@project.errors.full_messages)
        end
      end

      # DELETE /api/v1/projects/:id
      def destroy
        authorize @project, :destroy?
        @project.archived!
        render_success(message: "Project archived successfully")
      end

      # GET /api/v1/projects/:id/activities
      def activities
        acts = @project.activities.recent.limit(50)
        render_success(acts.map { |a| activity_json(a) })
      end

      # POST /api/v1/projects/:id/invite
      def invite
        result = Projects::InviteMemberService.call(
          project: @project,
          inviter: current_user,
          email:   params[:email],
          role:    params[:role] || "member"
        )

        if result.success?
          render_success(message: "Member invited successfully")
        else
          render_errors(result.errors)
        end
      end

      private

      def set_project
        @project = current_user.projects.find(params[:id])
      end

      def project_params
        params.require(:project).permit(:name, :description, :status)
      end

      def project_json(project, detailed: false)
        data = {
          id:          project.id,
          name:        project.name,
          description: project.description,
          status:      project.status,
          owner:       { id: project.owner.id, name: project.owner.name },
          completion:  project.completion_percentage,
          created_at:  project.created_at
        }

        if detailed
          data[:task_summary] = project.task_summary
          data[:members] = project.members.map do |m|
            { id: m.id, name: m.name, email: m.email }
          end
        end

        data
      end

      def activity_json(activity)
        {
          id:         activity.id,
          event:      activity.event,
          user:       { id: activity.user.id, name: activity.user.name },
          metadata:   activity.metadata,
          created_at: activity.created_at
        }
      end
    end
  end
end