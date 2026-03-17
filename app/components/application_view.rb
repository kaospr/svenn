class ApplicationView < Phlex::HTML
  include Phlex::Rails::Helpers::Routes
  include Phlex::Rails::Helpers::LinkTo
  include Phlex::Rails::Helpers::ButtonTo
  include Phlex::Rails::Helpers::FormWith
  include Phlex::Rails::Helpers::ContentFor
  include Phlex::Rails::Helpers::CSRFMetaTags
  include Phlex::Rails::Helpers::CSPMetaTag
  include Phlex::Rails::Helpers::StylesheetLinkTag
  include Phlex::Rails::Helpers::JavascriptImportmapTags
  include Phlex::Rails::Helpers::Flash
  include Phlex::Rails::Helpers::Request
  include Phlex::Rails::Helpers::TurboFrameTag
  include Phlex::Rails::Helpers::RadioButtonTag
  include Phlex::Rails::Helpers::TimeAgoInWords
  include RubyUI

  if defined?(Phlex::Rails::Helpers::T)
    include Phlex::Rails::Helpers::T
  end
end
