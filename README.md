# Taskflow

Taskflow is a full‑stack task management app:

- **Backend:** Rails 8.1 API (PostgreSQL) with Devise + JWT auth
- **Frontend:** React (Vite) Kanban board with drag & drop

## Features

- JWT authentication (`/auth/login`, `/auth/register`, `/auth/logout`)
- Projects and memberships
- Tasks with status workflow (`todo` → `in_progress` → `done`)
- Kanban drag & drop status updates
- Comments and labels

## Tech stack

- Ruby 3.4, Rails 8.1 (API-only)
- PostgreSQL
- Devise + devise-jwt
- React 19, Vite 7

## Local setup

### Prerequisites

- Ruby 3.4.x
- Node.js (LTS recommended)
- PostgreSQL running locally

### Backend (Rails)

From the repository root:

1. Install gems:
   - `bundle install`
2. Configure env (recommended):
   - Copy `.env.example` → `.env`
   - Set `SECRET_KEY_BASE` (generate with `bin/rails secret`)
   - Adjust DB settings if needed
3. Create DB + run migrations + seed:
   - `bin/rails db:create db:migrate db:seed`
4. Start the API:
   - `bin/rails server -p 3000`

### Frontend (React/Vite)

In a second terminal:

1. `cd frontend`
2. `npm install`
3. `npm run dev`

Open the URL Vite prints (usually `http://localhost:5173/`; if that port is taken it will use another).

The frontend dev server proxies:

- `/api/*` → `http://localhost:3000`
- `/auth/*` → `http://localhost:3000`

## Demo accounts

Seeding creates demo users:

- `john@taskflow.com` / `password123` (admin)
- `jane@taskflow.com` / `password123` (member)

## Useful commands

### Backend

- Run tests: `bundle exec rspec`
- Check autoloading: `bundle exec rails zeitwerk:check`

### Frontend

- Lint: `cd frontend && npm run lint`
- Build: `cd frontend && npm run build`

## API notes

- Base API prefix: `/api/v1`
- Current user endpoint: `GET /api/v1/users/me` (Bearer token required)
- JWT token is returned in:
  - Response header: `Authorization: Bearer <token>`
  - Response JSON: `data.token`
