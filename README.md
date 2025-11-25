# README

## Overview

This repository contains a Ruby on Rails prototype for a **task dashboard application**.
Users log in **anonymously** (no password-based authentication) and manage personal
tasks that are displayed on a dashboard.

High-level features (see `PROJECT_PLAN.md` for full details):

- **Anonymous Users** – lightweight login flow that creates or reuses a `User` record stored in the session.
- **Tasks** – each user owns a set of tasks with title, description, status, priority, and scheduled time.
- **Dashboard** – a dashboard page shows the current user’s tasks as cards (e.g., Today, Upcoming, Completed).
- **User Profile** – a profile page exposes basic settings such as display name and timezone.
- **Containerized Dev Environment** – Dev Container + Docker Compose stack with PostgreSQL and Redis.

This app is intended as a **prototype** but follows idiomatic Rails patterns
(RESTful controllers, models with validations and scopes, shared layout and partials)
to remain maintainable and close to production practices.

## Architecture Summary

- **Framework**: Ruby on Rails (see `.ruby-version` and `Gemfile` for exact versions).
- **Domain models** (planned):
  - `User` – represents an anonymous user with basic profile and settings.
  - `Task` – represents a task belonging to a user, with scheduling and status.
- **Key UI layers** (planned):
  - Application layout with a **top navigation bar** (links to Dashboard, Tasks, Profile).
  - **Dashboard** controller/view to show task cards.
  - **Tasks** controller for CRUD operations scoped to the current user.
  - **Profile** page for current user settings.
- **Infrastructure** (planned):
  - PostgreSQL as the primary database.
  - Redis as a backing service for future caching, background jobs, and Action Cable.

For a more detailed breakdown of epics, models, controllers, and infrastructure tasks, refer to:

- `PROJECT_PLAN.md`

## Development Setup

Two main workflows are supported conceptually:

1. **Local Ruby/Rails setup** on your machine.
2. **Containerized development** using Dev Containers + Docker Compose.

The exact commands and configuration will evolve as the prototype is implemented,
but the goals are:

- Use **PostgreSQL** in development (matching production-like deployments).
- Provide a **Dev Container** definition for an isolated, consistent environment.
- Provide a **Docker Compose** stack to run Rails + PostgreSQL + Redis together.

### 1. Local Development (non-containerized)

Typical Rails steps (subject to change as the app evolves):

1. Install Ruby as specified in `.ruby-version`.
2. Install dependencies:
   - `bundle install`
3. Set up the database:
   - `bin/rails db:prepare`
4. Start the Rails server:
   - `bin/rails server`

Additional configuration (e.g., environment variables for PostgreSQL) will be
documented as they are introduced.

### 2. Dev Containers (planned)

This project will include a **Dev Container** configuration (see the official
Rails guide on Dev Containers). The Dev Container will:

- Use a Docker image with the correct Ruby and system dependencies.
- Mount the project folder into the container.
- Run post-create steps such as `bundle install` and database setup.

With Dev Containers configured, you will be able to:

- Open the folder in a Dev Container–enabled editor.
- Develop and run the Rails app entirely inside the container.

### 3. Docker & Docker Compose (planned)

The repository already contains a `Dockerfile` optimized for production-like builds.
In addition, a `docker-compose.yml` configuration will be introduced to support local
development with a full stack:

- `web` – Rails app container built from the existing Dockerfile (or a dev-specific variant).
- `db` – PostgreSQL database container with a named volume for persistence.
- `redis` – Redis container for caching and future background job usage.

Once the Compose configuration is added, the typical workflow will look like:

```bash
docker compose up --build
```

This starts the web, db, and redis services. The Rails container entrypoint will be
responsible for running database setup tasks (e.g., `db:prepare`) before starting
the server.

One-off Rails commands will be runnable via:

```bash
docker compose run --rm web bin/rails <command>
```

See future updates to this README and `PROJECT_PLAN.md` as the implementation progresses.
