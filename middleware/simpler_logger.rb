require 'logger'

class SimplerLogger
  def initialize(app)
    @app = app
    @logger = Logger.new('log/app.log')
    @logger.formatter = proc do |severity, datetime, progname, msg|
      "#{msg}\n"
    end
  end

  def call(env)
    request = Rack::Request.new(env)
    log_request(request)
    status, headers, body = @app.call(env)
    log_response(status, headers, env)
    log_separator
    [status, headers, body]
  end

  private

  def log_request(request)
    @logger.info "Request: #{request.request_method} #{request.path}"
    @logger.info "Handler: #{env_to_handler(request.env)}"
    @logger.info "Parameters: #{request.params}"
  end

  def log_response(status, headers, env)
    response_content_type = headers['Content-Type']
    template = env['simpler.template'] || 'N/A'
    @logger.info "Response: #{status} #{Rack::Utils::HTTP_STATUS_CODES[status]} [#{response_content_type}] #{template}"
  end

  def env_to_handler(env)
    controller = env['simpler.controller']
    action = env['simpler.action']
    "#{controller.class}##{action}"
  end

  def log_separator
    @logger.info "--------------------------------------"
  end
end
