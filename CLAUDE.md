# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

AI-powered personal tutor app. Users submit subjects to learn, go through a wizard-style onboarding that generates topics via LLM, then receive scheduled homework (readings + quizzes) and periodic knowledge tests. Built as a Rails 8 monolith with LLM integration via `ruby_llm` gem (currently using Gemini 2.5 Flash).

## Development Commands

- **Start dev server:** `bin/dev` (runs Rails server, Tailwind watcher, and SolidQueue jobs via foreman)
- **Run all tests:** `bin/rails test`
- **Run single test file:** `bin/rails test test/models/user_test.rb`
- **Run single test by line:** `bin/rails test test/models/user_test.rb:42`
- **Run system tests:** `bin/rails test:system`
- **Lint:** `bin/rubocop`
- **Lint with autofix:** `bin/rubocop -a`
- **Security scan:** `bin/brakeman --no-pager`
- **Gem audit:** `bin/bundler-audit`
- **JS audit:** `bin/importmap audit`
- **DB setup:** `bin/rails db:prepare`

## Architecture

### Tech Stack
- Ruby 3.4.2, Rails 8.1.2, PostgreSQL
- Phlex for view components (not ERB)
- Tailwind CSS with light/dark theme support
- Hotwire (Turbo + Stimulus), importmap (no JS build step)
- SolidQueue for background jobs, SolidCache, SolidCable
- Pundit for authorization policies
- Custom session-based authentication (not Devise)

### Key Domain Model
User → Subject → Topic → Homework → HomeworkAttempt
Subject → KnowledgeTest → KnowledgeTestAttempt
Subject → LearningProfile, LearningGoal, LearningSession

### LLM Integration
- Model concerns handle AI content generation: `Subject::Onboarding` (topic generation), `Homework::ContentGeneration` (reading + quiz generation)
- Background jobs trigger LLM calls: `Onboarding::ProcessSubjectJob`, `ContentGeneration::GenerateHomeworkJob`
- LLM responses are parsed as JSON from structured prompts

### Views & Components
- Phlex components in `app/components/` (badge components for difficulty, mastery, status)
- Views use Phlex, not ERB partials
- Theme preference stored in `User.preferences` JSON column, set via `ApplicationController` before_action

### Multi-Database Setup
- `primary` — main app data
- `queue` — SolidQueue jobs
- `cache` / `cable` — SolidCache and SolidCable (production only)

## Testing

- Minitest (not RSpec)
- Fixtures in `test/fixtures/`
- SimpleCov with branch coverage enabled; LCOV output at `coverage/lcov.info`
- Tests run in parallel by default

## Linting

- RuboCop with `rubocop-rails-omakase` (Rails opinionated defaults)

## CI

GitHub Actions runs on PRs and pushes to `master`: Brakeman scan, bundler-audit, importmap audit, RuboCop lint. Tests are not yet in CI.

## Deployment

Docker multi-stage build + Kamal. Production uses Thruster + Puma.
