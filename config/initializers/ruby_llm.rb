# Configure RubyLLM with Anthropic Claude
RubyLLM.configure do |config|
  # Use Anthropic as the default provider
  config.default_model = "gemini-2.5-flash"

  # Set API key from environment variable
  config.gemini_api_key = Rails.application.credentials.gemini_api_key

  # Optional: Configure request timeouts
  config.request_timeout = 120

  # Optional: Configure logging
  config.logger = Rails.logger if Rails.env.development?
end
