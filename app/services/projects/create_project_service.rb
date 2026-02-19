module Projects
  class CreateProjectService < BaseService
    def initialize(owner:, params:)
      @owner  = owner
      @params = params
    end

    def call
      project = Project.new(@params.merge(owner: @owner))

      if project.save
        Activity.create!(
          event: "project_created",
          trackable: project,
          user: @owner,
          metadata: { project_name: project.name }
        )
        Success.new(project)
      else
        Failure.new(project.errors.full_messages)
      end
    end
  end
end