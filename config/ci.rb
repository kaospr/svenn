# Run using bin/ci

CI.run do
  step "Setup", "bin/setup --skip-server"

  step "Tests", "bin/rails test"

  step "Style: Ruby", "bin/rubocop"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"

  step "Coverage: Undercover", "bundle exec undercover --compare HEAD~1"
end
