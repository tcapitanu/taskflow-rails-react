module Api
  module V1
    class TasksController < BaseController
      before_action :set_project, only: [:index, :create]
      before_action :set_task,    only: [:show, :update, :destroy, :status]

      # GET /api/v1/projects/:project_id/tasks
      def index
        tasks = TaskQuery.new(
          @project.tasks.includes(:assignee, :labels, :created_by),
          filter_params
        ).call

        render_success(tasks.map { |t| task_json(t) })
      end

      # GET /api/v1/tasks/:id
      def show
        render_success(task_json(@task, detailed: true))
      end

      # POST /api/v1/projects/:project_id/tasks
      def create
        result = Tasks::CreateTaskService.call(
          project: @project,
          author:  current_user,
          params:  task_params
        )

        if result.success?
          render_success(task_json(result.value), status: :created)
        else
          render_errors(result.errors)
        end
      end

      # PATCH /api/v1/tasks/:id
      def update
        if @task.update(task_params)
          render_success(task_json(@task))
        else
          render_errors(@task.errors.full_messages)
        end
      end

      # PATCH /api/v1/tasks/:id/status
      def status
        result = Tasks::UpdateStatusService.call(
          task:       @task,
          user:       current_user,
          new_status: params[:status]
        )

        if result.success?
          render_success(task_json(result.value))
        else
          render_errors(result.errors)
        end
      end

      # DELETE /api/v1/tasks/:id
      def destroy
        result = Tasks::DeleteTaskService.call(
          task: @task,
          user: current_user
        )

        if result.success?
          render_success(message: "Task deleted successfully")
        else
          render_errors(result.errors)
        end
      end

      private

      def set_project
        @project = current_user.projects.find(params[:project_id])
      end

      def set_task
        @task = Task.joins(:project)
                    .where(projects: { id: current_user.projects })
                    .find(params[:id])
      end

      def task_params
        params.require(:task).permit(
          :title, :description, :status,
          :priority, :due_date, :assignee_id
        )
      end

      def filter_params
        # `:project_id` is present for nested routes and isn't used as a filter,
        # but permitting it prevents noisy "Unpermitted parameter" logs.
        params.permit(:project_id, :status, :priority, :assignee_id, :due_filter, :sort)
      end

      def task_json(task, detailed: false)
        data = {
          id:          task.id,
          title:       task.title,
          status:      task.status,
          priority:    task.priority,
          due_date:    task.due_date,
          overdue:     task.overdue?,
          days_to_due: task.days_until_due,
          assignee:    task.assignee ? { id: task.assignee.id, name: task.assignee.name } : nil,
          labels:      task.labels.map { |l| { id: l.id, name: l.name, color: l.color } },
          project_id:  task.project_id,
          created_at:  task.created_at
        }

        if detailed
          data[:description]    = task.description
          data[:comments_count] = task.comments.count
          data[:created_by]     = { id: task.created_by.id, name: task.created_by.name }
        end

        data
      end
    end
  end
end