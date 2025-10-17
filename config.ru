require_relative 'config/environment'
require_relative 'lib/simpler/middlewares/logger_middleware'

use Simpler::LoggerMiddleware

run Simpler.application
