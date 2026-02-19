class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  # Shared scopes available to all models
  scope :recent, -> { order(created_at: :desc) }
  scope :oldest, -> { order(created_at: :asc) }
end