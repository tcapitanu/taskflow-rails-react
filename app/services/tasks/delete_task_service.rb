module Tasks
  class DeleteTaskService < BaseService
    def initialize(task:, user:)
      @task = task
      @user = user
    end

    def call
      return Failure.new("Not authorized") unless authorized?

      if @task.destroy
        Success.new(message: "Task deleted successfully")
      else
        Failure.new("Could not delete task")
      end
    end

    private

    def authorized?
      @task.created_by == @user ||
        @task.project.memberships.admins.exists?(user: @user)
    end
  end
end