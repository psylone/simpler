require_relative 'config/environment'
require_relative 'lib/middleware/logger'

use LoggerForSimpler
use Rack::ContentType
run Simpler.application
