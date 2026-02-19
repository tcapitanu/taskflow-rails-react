class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  # Devise modules for authentication
  devise :database_authenticatable, :registerable,
        :recoverable, :validatable,
        :jwt_authenticatable, jwt_revocation_strategy: self

  include Devise::JWT::RevocationStrategies::JTIMatcher

  # ── Associations ──────────────────────────────────────
  has_many :memberships, dependent: :destroy
  has_many :projects, through: :memberships
  has_many :owned_projects, class_name: "Project",
                            foreign_key: :owner_id,
                            dependent: :destroy
  has_many :assigned_tasks, class_name: "Task",
                            foreign_key: :assignee_id
  has_many :created_tasks,  class_name: "Task",
                            foreign_key: :created_by_id
  has_many :comments,       foreign_key: :author_id,
                            dependent: :destroy
  has_many :activities,     dependent: :destroy

  # ── Validations ───────────────────────────────────────
  validates :name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :email, presence: true, uniqueness: { case_sensitive: false }

  # ── Enums ─────────────────────────────────────────────
  enum :role, { member: "member", admin: "admin" }

  # ── Scopes ────────────────────────────────────────────
  scope :admins, -> { where(role: "admin") }

  # ── Instance Methods ──────────────────────────────────
  def member_of?(project)
    memberships.exists?(project: project)
  end

  def admin_of?(project)
    memberships.exists?(project: project, role: "admin")
  end

  def display_name
    name.split.map(&:capitalize).join(" ")
  end
end
