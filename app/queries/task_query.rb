# Encapsulates all task filtering and sorting logic in one place
class TaskQuery
  def initialize(scope = Task.all, params = {})
    @scope  = scope
    @params = params
  end

  def call
    filter_by_status
    filter_by_priority
    filter_by_assignee
    filter_by_due_date
    sort_results
    @scope
  end

  private

  def filter_by_status
    return unless @params[:status].present?
    @scope = @scope.where(status: @params[:status])
  end

  def filter_by_priority
    return unless @params[:priority].present?
    @scope = @scope.where(priority: @params[:priority])
  end

  def filter_by_assignee
    return unless @params[:assignee_id].present?
    @scope = @scope.where(assignee_id: @params[:assignee_id])
  end

  def filter_by_due_date
    case @params[:due_filter]
    when "overdue"  then @scope = @scope.overdue
    when "due_soon" then @scope = @scope.due_soon
    when "no_date"  then @scope = @scope.where(due_date: nil)
    end
  end

  def sort_results
    case @params[:sort]
    when "priority" then @scope = @scope.by_priority
    when "due_date" then @scope = @scope.order(due_date: :asc)
    when "created"  then @scope = @scope.recent
    else                 @scope = @scope.recent
    end
  end
end