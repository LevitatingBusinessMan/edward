require "deep_merge"

module Edward
  # represents a file that may be converted
  class Page
    YAML_FRONT_MATTER_REGEXP = %r!\A(---\s*\n.*?\n?)^((---|\.\.\.)\s*$\n?)!m.freeze

    attr_reader :path, :layout, :yaml

    def initialize path, locals = {}
      @path = path
      @locals = locals || {}
      content = File.read(path)
      @yaml, @content = Page.extract_front_matter(content)
      @block = nil
      transform_option_keys(self[:options])
      @template = Tilt[path].new(self[:options]) { @content }
      add_layout(self[:layout]) if self[:layout]
    end

    # transform extensions from options to strings (for use in pipeline)
    def transform_option_keys options
      options&.transform_keys! { |k| Tilt.default_mapping.registered?(k.to_s) ? k.to_s : k }
    end

    # check if a file starts with yaml doc and can be mapped by tilt
    def self.page? path
      !Tilt.templates_for(path).empty? && YAML_FRONT_MATTER_REGEXP.match(File.read(path))
    end

    def render builder
      ctx = Edward::RenderContext.new(self, builder)
      @template.render(ctx, nil, &proc { @block.call(ctx) })
    end

    def self.extract_front_matter content
      if content =~ YAML_FRONT_MATTER_REGEXP
        yaml = YAML.safe_load(Regexp.last_match(1), symbolize_names: true, permitted_classes: [Symbol])
        content = Regexp.last_match.post_match
        [yaml, content]
      else
        [nil, content]
      end
    end

    # wrap this page in a layout
    def add_layout name
      layout_path = "_layouts/#{name}"
      yaml, content = Page.extract_front_matter(File.read(layout_path))
      next_layout = yaml&.dig(:layout)
      @yaml = yaml.deep_merge!(@yaml, knockout_prefix: "--") if yaml
      transform_option_keys(self[:options])
      inner_template = @template
      inner_block = @block
      @block = proc { |ctx| inner_template.render(ctx, nil, &inner_block) }
      @template = Tilt[layout_path].new(self[:options]) { content }
      add_layout(next_layout) if next_layout
    end

    def name
      File.basename(@path)
    end

    # the name of the new file
    def new_name
      File.basename(@path, '.' + Tilt.default_mapping.matched_extension(@path))
    end

    def dirname
      File.dirname(@path)
    end

    def new_path
      "#{dirname}/#{new_name}"
    end

    # The directory name if new_name is index.html.
    # Otherwise the full new path.
    def href
      if new_name == "index.html"
         "/" + dirname
      else
        "/#{dirname}/#{new_name}"
      end
    end

    def tag? tag
      @yaml&.dig(:tags)&.include? tag
    end

    def [](*keys)
      @yaml&.dig(*keys)
    end

  end
end

module Tilt
  class BaseMapping
    def matched_extension(file) = split(file).last
  end
end
