module RubyUI
  class Heading < Base
    LEVELS = {
      1 => "text-3xl font-bold tracking-tight font-serif",
      2 => "text-2xl font-bold tracking-tight font-serif",
      3 => "text-xl font-semibold tracking-tight font-serif",
      4 => "text-lg font-semibold tracking-tight"
    }.freeze

    def initialize(level: 1, **attrs)
      @level = level
      super(**attrs)
    end

    def view_template(&block)
      send(:"h#{@level}", **merged_attrs, &block)
    end

    private

    def default_attrs
      { class: LEVELS[@level] }
    end
  end
end
