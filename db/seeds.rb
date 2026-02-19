puts "🌱 Seeding database..."

# Clean slate
Activity.destroy_all
Comment.destroy_all
TaskLabel.destroy_all
Label.destroy_all
Task.destroy_all
Membership.destroy_all
Project.destroy_all
User.destroy_all

# ── Users ──────────────────────────────────────────────
john = User.create!(
  name:                  "John Doe",
  email:                 "john@taskflow.com",
  password:              "password123",
  password_confirmation: "password123",
  role:                  "admin",
  jti:                   SecureRandom.uuid
)

jane = User.create!(
  name:                  "Jane Smith",
  email:                 "jane@taskflow.com",
  password:              "password123",
  password_confirmation: "password123",
  jti:                   SecureRandom.uuid
)

puts "✅ Created #{User.count} users"

# ── Projects ───────────────────────────────────────────
project = Project.create!(
  name:        "TaskFlow MVP",
  description: "Building the TaskFlow application for the interview demo",
  owner:       john
)

project.memberships.create!(user: jane, role: "member")

puts "✅ Created #{Project.count} projects"

# ── Labels ─────────────────────────────────────────────
bug     = project.labels.create!(name: "Bug",     color: "#E84855")
feature = project.labels.create!(name: "Feature", color: "#2E86AB")
urgent  = project.labels.create!(name: "Urgent",  color: "#F0A500")

# ── Tasks ──────────────────────────────────────────────
t1 = project.tasks.create!(
  title:      "Set up Rails API with JWT auth",
  description: "Configure Devise + devise-jwt for token authentication",
  status:     "done",
  priority:   "high",
  created_by: john,
  assignee:   john,
  due_date:   1.week.ago
)

t2 = project.tasks.create!(
  title:      "Build React Kanban board",
  description: "Implement drag and drop with @dnd-kit",
  status:     "done",
  priority:   "high",
  created_by: john,
  assignee:   jane,
  due_date:   2.days.ago
)

t3 = project.tasks.create!(
  title:      "Implement Service Objects",
  description: "CreateTaskService, UpdateStatusService with Result pattern",
  status:     "in_progress",
  priority:   "normal",
  created_by: john,
  assignee:   john,
  due_date:   2.days.from_now
)

t4 = project.tasks.create!(
  title:      "Add RSpec test suite",
  description: "Unit tests for all service objects and request specs for API",
  status:     "in_progress",
  priority:   "normal",
  created_by: jane,
  assignee:   jane,
  due_date:   3.days.from_now
)

t5 = project.tasks.create!(
  title:      "Write API documentation",
  description: "Document all endpoints with request/response examples",
  status:     "todo",
  priority:   "low",
  created_by: john,
  due_date:   1.week.from_now
)

t6 = project.tasks.create!(
  title:      "Deploy to production with Docker",
  description: "Set up docker-compose for production deployment",
  status:     "todo",
  priority:   "urgent",
  created_by: john,
  assignee:   john,
  due_date:   5.days.from_now
)

# Labels
t1.labels << feature
t2.labels << feature
t3.labels << feature
t4.labels << bug
t6.labels << urgent

# Comments
t3.comments.create!(
  body:   "Service objects are working great, using the Result pattern",
  author: john
)
t3.comments.create!(
  body:   "Should we also add a UpdateTaskService?",
  author: jane
)
t4.comments.create!(
  body:   "Starting with the service object specs first",
  author: jane
)

puts "✅ Created #{Task.count} tasks"
puts "✅ Created #{Comment.count} comments"
puts ""
puts "🎉 Done! Login credentials:"
puts "   john@taskflow.com / password123  (admin)"
puts "   jane@taskflow.com / password123  (member)"