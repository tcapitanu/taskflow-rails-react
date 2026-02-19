module Tasks
  class UpdateStatusService < BaseService
    VALID_TRANSITIONS = {
      "todo"        => %w[in_progress],
      "in_progress" => %w[todo done],
      "done"        => %w[in_progress]
    }.freeze

    def initialize(task:, user:, new_status:)
      @task       = task
      @user       = user
      @new_status = new_status
    end

    def call
      return Failure.new("Invalid status") unless valid_status?
      return Failure.new("Transition not allowed") unless valid_transition?
      return Failure.new("Not authorized") unless authorized?

      if @task.update(status: @new_status)
        Success.new(@task)
      else
        Failure.new(@task.errors.full_messages)
      end
    end

    private

    def valid_status?
      Task.statuses.keys.include?(@new_status.to_s)
    end

    def valid_transition?
      allowed = VALID_TRANSITIONS[@task.status] || []
      allowed.include?(@new_status.to_s)
    end

    def authorized?
      project = @task.project
      project.members.include?(@user)
    end
  end
end