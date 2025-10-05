require 'json'

module Simpler
  class ResponseRenderer
    CONTENT_TYPES = {
      html: 'text/html',
      plain: 'text/plain',
      json: 'application/json'
    }.freeze

    def initialize(response, env)
      @response = response
      @env = env
    end

    def render(render_options)
      format = detect_format(render_options)
      set_content_type(format)
      generate_body(format, render_options)
    end

    private

    def detect_format(options)
      return :plain if options.is_a?(Hash) && options.key?(:plain)
      return :json if options.is_a?(Hash) && options.key?(:json)
      :html # по умалчанию, при nil
    end

    def set_content_type(format)
      @response['Content-Type'] = CONTENT_TYPES[format]
    end

    def generate_body(format, options)
      case format
      when :plain
        options[:plain].to_s
      when :json
        JSON.generate(options[:json])
      when :html
        render_template(options)
      end
    end

    def render_template(options)
      template = extract_template(options)
      @env['simpler.template'] = template if template
      
      # Создаем и рендерим view только для HTML
      View.new(@env).render(@env['simpler.controller_binding'])
    end

    def extract_template(options)
      case options
      when String, Symbol
        options.to_s
      when Hash
        options[:template]
      else
        nil
      end
    end
  end
end
