module Tasks
  class CreateTaskService < BaseService
    def initialize(project:, author:, params:)
      @project = project
      @author  = author
      @params  = params
    end

    def call
      return Failure.new("Not authorized to create tasks in this project") unless authorized?
      return Failure.new("Invalid priority") unless valid_priority?

      task = @project.tasks.build(
        @params.merge(created_by: @author)
      )

      if task.save
        notify_assignee(task) if task.assignee.present?
        Success.new(task)
      else
        Failure.new(task.errors.full_messages)
      end
    end

    private

    def authorized?
      @project.members.include?(@author)
    end

    def valid_priority?
      return true if @params[:priority].blank?
      Task.priorities.keys.include?(@params[:priority].to_s)
    end

    def notify_assignee(task)
      Activity.create!(
        event: "task_assigned",
        trackable: task,
        user: @author,
        metadata: {
          assignee_id: task.assignee_id,
          assignee_name: task.assignee.name,
          task_title: task.title
        }
      )
    end
  end
end