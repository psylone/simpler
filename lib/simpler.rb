require 'pathname'
require_relative 'simpler/application'
require_relative 'simpler/response_renderer'

module Simpler
  class << self
    def application
      Application.instance
    end

    def root
      Pathname.new(File.expand_path('..', __dir__))
    end
  end
end
