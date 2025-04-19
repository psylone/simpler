require 'logger'

class LoggerApp
  def initialize(app, **options)
    @logger = Logger.new(options[:log])
    @app = app
  end

  def call(env)
    status, headers, response = @app.call(env)
    @logger.info(log_struct(env))
    [status, headers, response]
  end

  private

  def log_struct(env)
    request_method = env['REQUEST_METHOD']
    request_path = env['PATH_INFO']
    header_content_type = env['simpler.controller'].response.headers['Content-Type']
    template = env['simpler.template']
    controller = env['simpler.controller'].class
    action = env['simpler.action']
    request_params = env['simpler.controller'].request.params
    response_status = env['simpler.controller'].response.status

    <<~LOG_STRUCT
      \nRequest: #{request_method} #{request_path}
      Handler: #{controller}##{action}
      Parameters: #{request_params}
      Response: #{response_status} [#{header_content_type}] #{template}
    LOG_STRUCT
  end
end
