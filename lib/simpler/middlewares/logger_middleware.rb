require 'logger'

module Simpler
  class LoggerMiddleware
    def initialize(app)
      @app = app
      log_dir = File.join(Dir.pwd, 'log')

      Dir.mkdir(log_dir) unless Dir.exist?(log_dir)
      @logger = Logger.new(File.join(log_dir, 'app.log'))
    end

    def call(env)
      req = Rack::Request.new(env)

      status, headers, body = begin
        @app.call(env)
      rescue => e
        status = 500
        headers = { 'content-type' => 'text/html' }
        body = ["Internal Server Error: #{e.message}"]
        [status, headers, body]
      end

      controller = env['simpler.controller']&.name || 'N/A'
      action     = env['simpler.action'] || 'N/A'
      template   = env['simpler.template'] || 'N/A'
      params     = req.params

      @logger.info("Request: #{req.request_method} #{req.fullpath}")
      @logger.info("Handler: #{controller}##{action}")
      @logger.info("Parameters: #{params}")
      @logger.info("Response: #{status} [#{headers['content-type']}] #{template}")
      @logger.info("---")

      [status, headers, body]
    end
  end
end
