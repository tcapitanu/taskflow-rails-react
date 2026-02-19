class Membership < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :user
  belongs_to :project

  # ── Validations ───────────────────────────────────────
  validates :role, inclusion: { in: %w[member admin] }
  validates :user_id, uniqueness: {
    scope: :project_id,
    message: "is already a member of this project"
  }

  # ── Enums ─────────────────────────────────────────────
  enum :role, { member: "member", admin: "admin" }

  # ── Scopes ────────────────────────────────────────────
  scope :admins,  -> { where(role: "admin") }
  scope :members, -> { where(role: "member") }
end
