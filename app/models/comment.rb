# == Schema Information
#
# Table name: comments
#
#  id         :integer          not null, primary key
#  author_id  :integer          not null
#  body       :text             not null
#  created_at :datetime         not null
#  task_id    :integer          not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_comments_on_author_id  (author_id)
#  index_comments_on_task_id    (task_id)
#

class Comment < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :task
  belongs_to :author, class_name: "User"

  # ── Validations ───────────────────────────────────────
  validates :body, presence: true, length: { minimum: 1, maximum: 2000 }

  # ── Callbacks ─────────────────────────────────────────
  after_create :log_activity

  private

  def log_activity
    Activity.create!(
      event: "comment_added",
      trackable: task,
      user: author,
      metadata: { comment_id: id, preview: body.truncate(100) }
    )
  end
end
