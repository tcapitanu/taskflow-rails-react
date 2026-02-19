class Activity < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :trackable, polymorphic: true
  belongs_to :user

  # ── Validations ───────────────────────────────────────
  EVENTS = %w[
    task_created
    task_completed
    status_changed
    task_assigned
    comment_added
    member_added
    project_created
  ].freeze

  validates :event, inclusion: { in: EVENTS }

  # ── Scopes ────────────────────────────────────────────
  scope :recent,      -> { order(created_at: :desc) }
  scope :for_event,   ->(event) { where(event: event) }
  scope :this_week,   -> { where(created_at: 1.week.ago..) }
end