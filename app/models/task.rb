class Task < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :project
  belongs_to :assignee,   class_name: "User", optional: true
  belongs_to :created_by, class_name: "User"
  has_many :task_labels,  dependent: :destroy
  has_many :labels,       through: :task_labels
  has_many :comments,     dependent: :destroy
  has_many :activities,   as: :trackable, dependent: :destroy

  # ── Validations ───────────────────────────────────────
  validates :title,    presence: true, length: { minimum: 3, maximum: 200 }
  validates :status,   inclusion: { in: %w[todo in_progress done] }
  validates :priority, inclusion: { in: %w[low normal high urgent] }

  # ── Enums ─────────────────────────────────────────────
  enum :status,   { todo: "todo", in_progress: "in_progress", done: "done" }
  enum :priority, { low: "low", normal: "normal", high: "high", urgent: "urgent" }

  # ── Callbacks ─────────────────────────────────────────
  after_create  :log_created
  after_update  :log_status_change, if: :saved_change_to_status?

  # ── Scopes ────────────────────────────────────────────
  scope :todo,        -> { where(status: "todo") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :done,        -> { where(status: "done") }
  scope :urgent,      -> { where(priority: "urgent") }
  scope :overdue,     -> { where("due_date < ?", Date.today).where.not(status: "done") }
  scope :by_priority, -> { order(priority: :desc) }
  scope :due_soon,    -> { where(due_date: Date.today..3.days.from_now) }

  # ── Instance Methods ──────────────────────────────────
  def overdue?
    due_date.present? && due_date < Date.today && !done?
  end

  def days_until_due
    return nil unless due_date
    (due_date - Date.today).to_i
  end

  private

  def log_created
    activities.create!(
      event: "task_created",
      user: created_by,
      trackable: self,
      metadata: { title: title, priority: priority }
    )
  end

  def log_status_change
    activities.create!(
      event: "status_changed",
      user: assignee || created_by,
      trackable: self,
      metadata: {
        from: status_before_last_save,
        to: status
      }
    )
  end
end
