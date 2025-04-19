require_relative 'config/environment'
require_relative 'lib/middleware/logger'

use LoggerApp, log: File.expand_path('log/app.log', __dir__)
run Simpler.application
