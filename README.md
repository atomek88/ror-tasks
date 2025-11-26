# README

## Overview

This repository contains a Ruby on Rails prototype for a **task dashboard application** with reminder notifications.
Users can log in, manage personal tasks, and receive reminder notifications for scheduled tasks.

## Features

### User Management

- **Username-Based Login** – Enter a username to create or reuse a user account (no password required)
- **Anonymous Login** – Quick access without any credentials
- **User Profile** – Customize display name, timezone, email, password, first name, and last name
- **Session Management** – Persistent sessions with secure logout

### Task Management

- **Full CRUD Operations** – Create, read, update, and delete tasks
- **Task Attributes**:
  - Title and description
  - Status tracking (pending, in-progress, done)
  - Priority levels (low, medium, high)
  - Scheduled time for reminders
  - Completion timestamps
- **Task Organization** – Tasks are grouped on the dashboard by Today, Upcoming, and Completed
- **Horizontal Scrollable Cards** – Modern UI with task cards that scroll horizontally

### Reminder System

- **Scheduled Reminders** – Set reminder times for tasks
- **Smart Notifications** – Wisper-based pub/sub event system for reminder delivery
- **Dashboard Alerts** – Visual reminder banners on the dashboard for overdue tasks
- **Dismissible Notifications** – One-click dismiss for reminder alerts
- **Automated Scheduler** – Background service to check and deliver due reminders

### Developer Experience

- **Docker Compose Stack** – Full containerized development environment
- **Dev Containers** – VS Code Dev Container support
- **PostgreSQL Database** – Production-ready database setup
- **Redis Integration** – Ready for caching and background jobs
- **Comprehensive Test Suite** – RSpec with 68 passing specs using FactoryBot
- **Service Objects** – Clean architecture with Wisper event broadcasting

This app follows idiomatic Rails patterns (RESTful controllers, models with validations and scopes, service objects, shared layout and partials) to remain maintainable and close to production practices.

## Tech Stack

- **Framework**: Ruby on Rails 8.1.1
- **Ruby**: 3.4.7
- **Database**: PostgreSQL (via Docker or local)
- **Cache/Jobs**: Redis
- **Testing**: RSpec with FactoryBot
- **Event System**: Wisper for pub/sub patterns
- **Containerization**: Docker & Docker Compose

## Getting Started

You can run this application either **locally** or using **Docker Compose**. Both approaches are fully supported.

### Prerequisites

**For Local Development:**

- Ruby 3.4.7 (see `.ruby-version`)
- PostgreSQL 14+
- Redis (optional, for future features)
- Bundler gem

**For Docker Development:**

- Docker Desktop or Docker Engine
- Docker Compose V2+

---

## Option 1: Docker Setup (Recommended)

The easiest way to get started is with Docker Compose, which handles all dependencies automatically.

### 1. Start the Application

```bash
# Build and start all services (web, PostgreSQL, Redis)
docker-compose up --build
```

The app will be available at: **http://localhost:3000**

### 2. Run Database Migrations

In a new terminal, run migrations:

```bash
docker-compose exec web bin/rails db:migrate
docker-compose exec web bin/rails db:migrate RAILS_ENV=test
```

### 3. Install Dependencies (if needed)

If you add new gems to the `Gemfile`:

```bash
docker-compose exec web bundle install
docker-compose down
docker-compose up --build
```

### 4. Run Tests

```bash
docker-compose exec web bundle exec rspec
```

### 5. Run Rails Console

```bash
docker-compose exec web bin/rails console
```

### 6. Stop the Application

```bash
docker-compose down
```

---

## Option 2: Local Setup

For local development without Docker:

### 1. Install Dependencies

```bash
bundle install
```

### 2. Setup PostgreSQL

Ensure PostgreSQL is running locally and create the database:

```bash
# Create database
bin/rails db:create

# Run migrations
bin/rails db:migrate
bin/rails db:migrate RAILS_ENV=test
```

**Database Configuration:**
The app expects PostgreSQL to be available. Update `config/database.yml` if your PostgreSQL runs on non-standard settings.

### 3. Setup Redis (Optional)

Redis is included for future caching and background jobs. If running locally:

```bash
# Install Redis (macOS)
brew install redis

# Start Redis
brew services start redis
```

### 4. Start the Rails Server

```bash
bin/rails server
```

The app will be available at: **http://localhost:3000**

### 5. Run Tests

```bash
bundle exec rspec
```

---

## Running the Reminder Scheduler

The reminder system includes a naive scheduler that checks for due reminders. Run it with:

**Docker:**

```bash
docker-compose exec web bin/rails reminders:run_scheduler
```

**Local:**

```bash
bin/rails reminders:run_scheduler
```

For production, you would set this up as a cron job or background worker.

---

## Common Tasks

### Create a New Migration

**Docker:**

```bash
docker-compose exec web bin/rails generate migration MigrationName
docker-compose exec web bin/rails db:migrate
```

**Local:**

```bash
bin/rails generate migration MigrationName
bin/rails db:migrate
```

### Run Specific Tests

**Docker:**

```bash
docker-compose exec web bundle exec rspec spec/models/user_spec.rb
```

**Local:**

```bash
bundle exec rspec spec/models/user_spec.rb
```

### Access Database Console

**Docker:**

```bash
docker-compose exec db psql -U postgres -d myapp_development
```

**Local:**

```bash
psql -U your_username -d myapp_development
```

---

## Project Structure

```
myapp/
├── app/
│   ├── controllers/       # RESTful controllers
│   ├── models/            # User, Task, UserReminderNotification
│   ├── services/          # Business logic (CreateTaskService, ReminderScheduler)
│   ├── subscriptions/     # Wisper event subscribers
│   └── views/             # ERB templates
├── config/
│   ├── initializers/      # Wisper subscriptions
│   └── routes.rb          # Application routes
├── db/
│   └── migrate/           # Database migrations
├── spec/                  # RSpec test suite
│   ├── factories/         # FactoryBot factories
│   ├── models/            # Model specs
│   ├── requests/          # Request specs
│   ├── services/          # Service specs
│   └── subscriptions/     # Subscription specs
└── lib/tasks/             # Rake tasks (reminders)
```

---

## Testing

The application has comprehensive test coverage with RSpec:

- **68 passing specs**
- **Model tests**: Validations, associations, timestamps
- **Request tests**: Full HTTP request/response cycles
- **Service tests**: Business logic and Wisper events
- **Subscription tests**: Event handling

Run the full suite:

```bash
# Docker
docker-compose exec web bundle exec rspec

# Local
bundle exec rspec
```

---

## Additional Documentation

For detailed implementation plans and feature roadmaps, see:

- `PROJECT_PLAN.md` - Detailed epics and implementation tasks
