module RubyUI
  class Base < Phlex::HTML
    MERGER = TailwindMerge::Merger.new

    def initialize(**user_attrs)
      @user_attrs = user_attrs
    end

    private

    def default_attrs
      {}
    end

    def merged_attrs
      attrs = default_attrs.dup
      user = @user_attrs.dup
      user_class = user.delete(:class)
      attrs_class = attrs.delete(:class)

      merged = attrs.merge(user)
      if attrs_class || user_class
        merged[:class] = MERGER.merge([ attrs_class, user_class ].compact.join(" "))
      end
      merged
    end
  end
end
