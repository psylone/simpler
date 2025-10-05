require 'logger'
require 'fileutils'

module Simpler
  module Middleware
    class Logger
      LOG_FILE = 'log/app.log'

      def initialize(app)
        @app = app
        ensure_log_directory
        @logger = setup_logger
      end

      def call(env)
        status, headers, body = @app.call(env)
        
        log_request(env)
        log_response(status, headers, env)
        
        [status, headers, body]
      end

      private

      def ensure_log_directory
        FileUtils.mkdir_p(File.dirname(LOG_FILE))
      end

      def setup_logger
        ::Logger.new(LOG_FILE)
      end

      def log_request(env)
        request = Rack::Request.new(env)
        controller = env['simpler.controller']
        action = env['simpler.action']

        url = build_full_url(env)
        handler = controller && action ? "#{controller.class.name}##{action}" : 'Unknown'
        parameters = collect_parameters(request, env)

        @logger.info("Request: #{env['REQUEST_METHOD']} #{url}")
        @logger.info("Handler: #{handler}")
        @logger.info("Parameters: #{parameters}")
      end

      def log_response(status, headers, env)
        status_text = Rack::Utils::HTTP_STATUS_CODES[status] || 'Unknown'
        content_type = headers['Content-Type'] || 'unknown'
        template = env['simpler.template'] || ''
        template_part = template.empty? ? '' : " #{template}"
        
        @logger.info("Response: #{status} #{status_text} [#{content_type}]#{template_part}")
      end

      def build_full_url(env)
        path = env['PATH_INFO']
        query = env['QUERY_STRING']
        query.empty? ? path : "#{path}?#{query}"
      end

      def collect_parameters(request, env)
        params = {}
        params.merge!(request.GET)
        params.merge!(request.POST) if request.post?
        params.merge!(env['simpler.route_params'] || {})
        params
      end
    end
  end
end
