# Project Plan – Rails Task Dashboard Prototype

## 1. Vision & Goals

Build a small, production-friendly Rails web app prototype for managing tasks with:

- **Anonymous users** (no password-based auth; frictionless entry).
- **Users & Tasks domain** with sensible validations and associations.
- **Dashboard** that shows a user’s tasks as cards.
- **User profile page** with basic settings.
- **Modern Rails conventions** (RESTful controllers, partials, view helpers, services where appropriate).
- **Containerized environment** using Dev Containers and **Docker Compose with PostgreSQL + Redis** for reproducible dev and future scale.

This plan is structured as **epics** and **main tasks** to guide implementation.

---

## 2. Domain & Data Modeling

### Epic A – Users & Anonymous Login

**Goals:** Represent users in the database and allow frictionless, anonymous logins.

**Main tasks:**

- **A1 – Create `User` model**
  - Attributes: `display_name:string`, `timezone:string`, `settings:jsonb` (for simple key–value app settings), timestamps.
  - Add validations (e.g., max length for `display_name`).
  - Add scopes/helpers (e.g., `#preferred_timezone` with sensible default).
- **A2 – Implement anonymous login flow**
  - Add a simple `SessionsController` with `create` and `destroy` actions.
  - When user “logs in”:
    - Create a new `User` record (or reuse if stored in a cookie/session).
    - Store `user_id` in the Rails session.
  - No passwords or email – this is **not for production auth**, just a prototype.
  - Add a helper `current_user` and `require_current_user` filter in `ApplicationController`.
- **A3 – Guest re-identification (optional)**
  - Use a signed cookie to reconnect returning visitors to their previous `User` record.
  - Provide a way to “Reset user” (clear session & cookie) from profile.

---

### Epic B – Tasks & Scheduling

**Goals:** Represent tasks, their scheduling, and state for each user.

**Main tasks:**

- **B1 – Create `Task` model**
  - Attributes (initial set):
    - `user:references`
    - `title:string`
    - `description:text`
    - `status:string` (e.g. `pending`, `in_progress`, `done`)
    - `priority:string` (e.g. `low`, `medium`, `high`)
    - `scheduled_for:datetime` (used to group/show on dashboard)
    - `completed_at:datetime`
    - Timestamps.
  - Add indexes on `user_id`, `scheduled_for`, `status`.
- **B2 – Task validations & scopes**
  - Presence: `user`, `title`.
  - Length checks for `title`, `description`.
  - Inclusion validations for `status` and `priority`.
  - Useful scopes, e.g. `for_user(user)`, `scheduled_for_today`, `upcoming`, `completed`.
- **B3 – Basic task CRUD**
  - Generate `TasksController` with standard RESTful actions: `index`, `new`, `create`, `edit`, `update`, `destroy`.
  - Restrict queries to `current_user.tasks` only.
  - Use strong parameters and flash messages.
- **B4 – Task state transitions (optional)**
  - Introduce a simple service or model methods for transitions: `start!`, `complete!`, `reopen!`.
  - Ensure they set `status` + `completed_at` consistently.

---

## 3. UI & Navigation

### Epic C – Layout, Navigation & Shared Components

**Goals:** Provide a consistent layout with a top navigation bar and basic styling.

**Main tasks:**

- **C1 – Application layout**
  - Update `app/views/layouts/application.html.erb` to include:
    - Top navigation bar with:
      - App name / logo.
      - Links: Dashboard, Tasks, Profile.
      - A simple indication of the current user (e.g., `display_name` or anonymized ID).
    - Flash messages area (notice/alert).
    - Responsive container for page content.
- **C2 – Navigation partials**
  - Extract the nav bar into a partial (e.g., `app/views/shared/_navbar.html.erb`).
  - Use Rails path helpers for routes.
- **C3 – Base styling**
  - Decide on a minimal styling approach (e.g., simple CSS via `app/assets/stylesheets`, Tailwind, or Bootstrap if already preferred later).
  - Ensure pages are readable and usable on desktop and tablet.

---

### Epic D – Dashboard

**Goals:** Provide a dashboard page that surfaces relevant task information in cards.

**Main tasks:**

- **D1 – Dashboard route & controller**
  - Add `DashboardsController` with `show` action (or `DashboardController#index`).
  - Route: `GET /dashboard` mapped to the controller; set as root path after login.
- **D2 – Dashboard query & view**
  - Show tasks for the current user, grouped by time (e.g., Today, Upcoming, Completed).
  - Display tasks as cards with:
    - Title
    - Status & priority badge
    - Scheduled date/time
    - Short description preview
    - Actions (edit, mark done).
- **D3 – Empty states & UX**
  - If the user has no tasks, show a friendly empty state with a link to create the first task.
  - Make it easy to navigate between dashboard and full task list.

---

### Epic E – User Profile Page

**Goals:** Allow users to view and adjust basic settings.

**Main tasks:**

- **E1 – Profile controller & route**
  - Add `ProfilesController` with `show` and `update` actions (or `UsersController#show/update` scoped to `current_user`).
  - Route: e.g., `GET /profile` mapped to current user; no need for arbitrary `:id` since we use session.
- **E2 – Profile view**
  - Show fields like `display_name`, `timezone`, and any basic preferences stored in `settings`.
  - Allow editing via a simple form.
- **E3 – Settings persistence**
  - Use strong parameters to permit only allowed settings.
  - Consider a small PORO or service for reading/writing JSONB settings keys.

---

## 4. Infrastructure & Environment

### Epic F – Database & Persistence (PostgreSQL)

**Goals:** Use PostgreSQL locally and in containers to mirror realistic production setups.

**Main tasks:**

- **F1 – Configure database.yml for PostgreSQL**
  - Ensure development and test environments use PostgreSQL.
  - Use environment variables for host, port, username, password.
- **F2 – Migrations**
  - Add migrations for `users` and `tasks` according to Epics A and B.
  - Run `db:migrate` and verify schema.
- **F3 – Seed data**
  - Add `db/seeds.rb` entries for a sample user and several tasks for demo purposes.

---

### Epic G – Redis Integration (Future-Ready)

**Goals:** Prepare for background jobs, caching, and Action Cable using Redis.

**Main tasks:**

- **G1 – Add Redis configuration**
  - Configure Redis URL via environment variable (e.g., `REDIS_URL`).
  - Wire it into Rails cache store and job queue adapter when/if needed.
- **G2 – Prepare for background jobs (optional)**
  - Decide on Active Job backend (e.g., Sidekiq in the future, or default async for now).
  - Keep Redis container in Docker Compose to support future jobs and Action Cable.

---

### Epic H – Dev Containers & Local Development

**Goals:** Provide a reproducible development environment across platforms.

**Main tasks:**

- **H1 – Dev Container definition**
  - Add `.devcontainer/devcontainer.json` describing:
    - Base image / Dockerfile to use (may reuse parts of existing `Dockerfile` or a lighter dev variant).
    - Extensions for Ruby/Rails, PostgreSQL tooling, etc.
    - Forwarded ports (Rails server, possibly Sidekiq/Redis dashboard later).
  - Mount the project into the container and configure default `postCreateCommand` (e.g., bundle install, yarn/npm install if used).
- **H2 – Dev Dockerfile**
  - Option A: Reuse the existing `Dockerfile` with development overrides.
  - Option B: Create a dedicated `Dockerfile.dev` oriented to development (less strict, includes build tools, Node/Yarn if needed).
- **H3 – Document usage**
  - Add Dev Container usage instructions to `README.md`.

---

### Epic I – Docker & Docker Compose (Web + PostgreSQL + Redis)

**Goals:** Run the app locally using Docker Compose with a Postgres + Redis stack.

**Main tasks:**

- **I1 – Review existing `Dockerfile`**
  - Currently tailored for production builds (multi-stage, Thruster/Thrust, etc.).
  - Decide whether to:
    - Use as-is for production-like dev, or
    - Introduce a simplified dev Dockerfile that uses `RAILS_ENV=development`.
- **I2 – Create `docker-compose.yml`**
  - Define services:
    - `web`: Rails app container (build from `Dockerfile` or `Dockerfile.dev`).
    - `db`: PostgreSQL with persisted volume.
    - `redis`: Redis with default config for future caching/jobs.
  - Network the containers together; configure environment variables (DB/Redis URLs) for the app.
- **I3 – Entrypoint & migrations**
  - Ensure the container entrypoint runs `db:prepare` (or `db:create db:migrate`) before starting the server.
- **I4 – Document commands**
  - Add to `README.md`:
    - How to start: `docker compose up`.
    - How to run one-off tasks: `docker compose run web bin/rails ...`.

---

## 5. Testing & Quality

### Epic J – Testing & Linting

**Goals:** Keep the prototype stable and maintainable.

**Main tasks:**

- **J1 – Model tests**
  - Add tests for `User` and `Task` models (validations, scopes, basic behavior).
- **J2 – Request/system tests**
  - Cover dashboard access, task creation, and profile updates.
- **J3 – RuboCop & style**
  - Use existing `.rubocop.yml` for basic style checks.
  - Add CI step later (GitHub Actions) if desired.

---

## 6. Milestones / Implementation Order

1. **Milestone 1 – Foundations**

   - [DONE] Configure PostgreSQL (development/test use PostgreSQL; Docker Compose provides a Postgres service).
   - [DONE] Create `User` and `Task` models + migrations.
   - [DONE] Implement anonymous login & `current_user` (including reset flow and request specs).

2. **Milestone 2 – Core UI**

   - [DONE] Application layout + navbar.
   - [DONE] Dashboard page with task cards and basic Today / Upcoming / Completed grouping.
   - [DONE] Basic task CRUD (TasksController, forms, and views).

3. **Milestone 3 – Profile & Settings**

   - [IN PROGRESS] Profile page for current user.
   - [IN PROGRESS] Edit basic settings (display name, timezone).

4. **Milestone 4 – Dev Experience**

   - [DONE] Dev Container configuration.
   - [DONE] Docker Compose (`web`, `db`, `redis`) for local runs.

5. **Milestone 5 – Hardening**
   - [IN PROGRESS] Add tests for models and main flows (model specs for `User` and `Task`, plus request specs for anonymous sessions, tasks, and dashboard access are in place).
   - [DONE] Refine documentation in `README.md`.

This plan should be refined as the prototype evolves, but it provides a solid, Rails-idiomatic structure to build a maintainable task dashboard application with containerized infrastructure.
