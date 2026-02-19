# All services inherit from this — provides the .call class method shortcut
class BaseService
  def self.call(...)
    new(...).call
  end
end