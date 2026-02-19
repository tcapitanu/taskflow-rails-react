class Failure
  attr_reader :errors

  def initialize(errors = [])
    @errors = Array(errors)
  end

  def success? = false
  def failure? = true

  def error_message
    errors.join(", ")
  end
end