# frozen_string_literal: true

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
        start = Time.now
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
        ::Logger.new(LOG_FILE, 'daily')
      end

      def log_request(env)
        request = Rack::Request.new(env)
        controller = env['simpler.controller']
        action = env['simpler.action']

        message = []
        message << "Request: #{env['REQUEST_METHOD']} #{env['PATH_INFO']}#{env['QUERY_STRING'].empty? ? '' : "?#{env['QUERY_STRING']}"}"
        message << "Handler: #{controller.class.name}##{action}" if controller && action
        message << "Parameters: #{collect_parameters(request, env)}"

        @logger.info(message.join("\n"))
      end

      def log_response(status, headers, env)
        message = "Response: #{status} #{Rack::Utils::HTTP_STATUS_CODES[status]}"
        message << " [#{headers['Content-Type']}]"
        message << " #{env['simpler.template']}" if env['simpler.template']

        @logger.info(message)
      end

      def collect_parameters(request, env)
        params = {}

        # Query parameters
        params.merge!(request.GET)

        # POST parameters
        params.merge!(request.POST) if request.post?

        # Route parameters
        params.merge!(env['simpler.route_params'] || {})

        params
      end
    end
  end
end
