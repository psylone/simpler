# frozen_string_literal: true

module Simpler
  class Router
    class Route
      attr_reader :controller, :action

      def initialize(method, path, controller, action)
        @method = method
        @path = normalize_path(path)
        @controller = controller
        @action = action
      end

      def match?(method, request_path)
        @method == method && normalize_path(request_path) == @path
      end

      private

      def normalize_path(path)
        path.chomp('/')
      end
    end
  end
end
