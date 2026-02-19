class Label < ApplicationRecord
  # ── Associations ──────────────────────────────────────
  belongs_to :project
  has_many :task_labels, dependent: :destroy
  has_many :tasks, through: :task_labels

  # ── Validations ───────────────────────────────────────
  validates :name,  presence: true, length: { maximum: 30 }
  validates :color, presence: true,
                    format: { with: /\A#[0-9A-Fa-f]{6}\z/,
                              message: "must be a valid hex color (e.g. #FF0000)" }
end
