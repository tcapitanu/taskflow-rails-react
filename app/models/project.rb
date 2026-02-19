class Project < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :owner, class_name: "User"
  has_many :memberships, dependent: :destroy
  has_many :members, through: :memberships, source: :user
  has_many :tasks, dependent: :destroy
  has_many :labels, dependent: :destroy
  has_many :activities, as: :trackable, dependent: :destroy

  # ── Validations ───────────────────────────────────────
  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :status, inclusion: { in: %w[active archived] }

  # ── Enums ─────────────────────────────────────────────
  enum :status, { active: "active", archived: "archived" }

  # ── Callbacks ─────────────────────────────────────────
  after_create :add_owner_as_admin

  # ── Scopes ────────────────────────────────────────────
  scope :active,   -> { where(status: "active") }
  scope :archived, -> { where(status: "archived") }

  # ── Instance Methods ──────────────────────────────────
  def completion_percentage
    return 0 if tasks.count.zero?
    (tasks.done.count.to_f / tasks.count * 100).round
  end

  def task_summary
    {
      total: tasks.count,
      todo: tasks.todo.count,
      in_progress: tasks.in_progress.count,
      done: tasks.done.count
    }
  end

  private

  def add_owner_as_admin
    memberships.create!(user: owner, role: "admin")
  end
end