module Projects
  class InviteMemberService < BaseService
    def initialize(project:, inviter:, email:, role: "member")
      @project = project
      @inviter = inviter
      @email   = email
      @role    = role
    end

    def call
      return Failure.new("Not authorized to invite members") unless authorized?

      user = User.find_by(email: @email)
      return Failure.new("No user found with email #{@email}") unless user
      return Failure.new("User is already a member") if already_member?(user)

      membership = @project.memberships.build(user: user, role: @role)

      if membership.save
        Activity.create!(
          event: "member_added",
          trackable: @project,
          user: @inviter,
          metadata: {
            invited_user_id: user.id,
            invited_user_name: user.name,
            role: @role
          }
        )
        Success.new(membership)
      else
        Failure.new(membership.errors.full_messages)
      end
    end

    private

    def authorized?
      @project.memberships.admins.exists?(user: @inviter)
    end

    def already_member?(user)
      @project.members.include?(user)
    end
  end
end