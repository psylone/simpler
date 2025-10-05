require_relative 'config/environment'
require_relative 'lib/simpler/middleware/logger'

use Simpler::Middleware::Logger
run Simpler.application
