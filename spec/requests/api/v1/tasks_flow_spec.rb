require "rails_helper"

RSpec.describe "Tasks flow", type: :request do
  let(:headers) { { "ACCEPT" => "application/json", "CONTENT_TYPE" => "application/json" } }

  def json
    JSON.parse(response.body)
  end

  def login_token_for(user)
    post "/auth/login",
      params: { user: { email: user.email, password: "password123" } }.to_json,
      headers: headers

    body_token = JSON.parse(response.body).dig("data", "token")
    header_token = response.headers["Authorization"]&.sub(/^Bearer\s+/, "")
    body_token.presence || header_token
  end

  it "creates a project then creates a task under it" do
    user = create(:user, password: "password123", password_confirmation: "password123")
    token = login_token_for(user)
    expect(token).to be_present

    auth_headers = headers.merge("Authorization" => "Bearer #{token}")

    post "/api/v1/projects",
      params: { project: { name: "Demo", description: "Test", status: "active" } }.to_json,
      headers: auth_headers

    expect(response).to have_http_status(:created)
    project_id = json.dig("data", "id")
    expect(project_id).to be_present

    post "/api/v1/projects/#{project_id}/tasks",
      params: {
        task: {
          title: "Build the React frontend",
          description: "Create the Kanban board with drag and drop",
          priority: "high",
          due_date: "2026-03-01"
        }
      }.to_json,
      headers: auth_headers

    expect(response).to have_http_status(:created)
    expect(json.dig("data", "project_id")).to eq(project_id)
    expect(json.dig("data", "priority")).to eq("high")
  end
end
