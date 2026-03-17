module RubyUI
  extend Phlex::Kit
end

Rails.autoloaders.main.inflector.inflect("ruby_ui" => "RubyUI")

Rails.autoloaders.main.push_dir(
  "#{Rails.root}/app/components/ruby_ui", namespace: RubyUI
)

Rails.autoloaders.main.collapse("#{Rails.root}/app/components/ruby_ui/*")
