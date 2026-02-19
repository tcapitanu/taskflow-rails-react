require "rails_helper"

RSpec.describe "Auth flow", type: :request do
  let(:headers) { { "ACCEPT" => "application/json", "CONTENT_TYPE" => "application/json" } }

  def json
    JSON.parse(response.body)
  end

  it "returns a JWT in JSON on login" do
    user = create(:user, password: "password123", password_confirmation: "password123")

    post "/auth/login",
      params: { user: { email: user.email, password: "password123" } }.to_json,
      headers: headers

    expect(response).to have_http_status(:ok)
    expect(json.dig("data", "token")).to be_present
    expect(response.headers["Authorization"]).to match(/^Bearer\s+/)
  end

  it "returns a JWT in JSON on register" do
    email = "reg_#{SecureRandom.hex(6)}@example.com"

    post "/auth/register",
      params: {
        user: {
          name: "John Doe",
          email: email,
          password: "password123",
          password_confirmation: "password123"
        }
      }.to_json,
      headers: headers

    expect(response).to have_http_status(:created)
    expect(json.dig("data", "token")).to be_present
    expect(response.headers["Authorization"]).to match(/^Bearer\s+/)
  end
end
