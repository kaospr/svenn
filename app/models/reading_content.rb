class ReadingContent < ApplicationRecord
  belongs_to :homework

  enum :content_format, { markdown: 0, html: 1 }

  validates :content, presence: true
end
