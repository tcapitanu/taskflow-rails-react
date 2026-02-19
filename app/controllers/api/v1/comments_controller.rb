module Api
  module V1
    class CommentsController < BaseController
      before_action :set_task
      before_action :set_comment, only: [:destroy]

      # GET /api/v1/tasks/:task_id/comments
      def index
        comments = @task.comments.includes(:author).recent
        render_success(comments.map { |c| comment_json(c) })
      end

      # POST /api/v1/tasks/:task_id/comments
      def create
        comment = @task.comments.build(
          body:   params[:body],
          author: current_user
        )

        if comment.save
          render_success(comment_json(comment), status: :created)
        else
          render_errors(comment.errors.full_messages)
        end
      end

      # DELETE /api/v1/tasks/:task_id/comments/:id
      def destroy
        if @comment.author == current_user
          @comment.destroy
          render_success(message: "Comment deleted")
        else
          render_error("Not authorized", status: :forbidden)
        end
      end

      private

      def set_task
        @task = Task.find(params[:task_id])
      end

      def set_comment
        @comment = @task.comments.find(params[:id])
      end

      def comment_json(comment)
        {
          id:         comment.id,
          body:       comment.body,
          author:     { id: comment.author.id, name: comment.author.name },
          created_at: comment.created_at
        }
      end
    end
  end
end