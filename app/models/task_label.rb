# == Schema Information
#
# Table name: task_labels
#
#  id         :integer          not null, primary key
#  created_at :datetime         not null
#  label_id   :integer          not null
#  task_id    :integer          not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_task_labels_on_label_id              (label_id)
#  index_task_labels_on_task_id               (task_id)
#  index_task_labels_on_task_id_and_label_id  (task_id,label_id) UNIQUE
#

class TaskLabel < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :task
  belongs_to :label

  # ── Validations ───────────────────────────────────────
  validates :task_id, uniqueness: {
    scope: :label_id,
    message: "already has this label"
  }
end
