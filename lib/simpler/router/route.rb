# frozen_string_literal: true

module Simpler
  class Router
    class Route
      attr_reader :controller, :action, :params_pattern

      def initialize(method, path, controller, action)
        @method = method
        @path = normalize_path(path)
        @controller = controller
        @action = action
        @params_pattern = build_params_pattern(path)
      end

      def match?(method, request_path)
        @method == method && path_match?(normalize_path(request_path))
      end

      def extract_params(request_path)
        return {} unless @params_pattern

        matches = normalize_path(request_path).match(@params_pattern)
        return {} unless matches

        matches.named_captures.transform_keys(&:to_sym)
      end

      private

      def normalize_path(path)
        path.chomp('/')
      end

      def build_params_pattern(path)
        return nil unless path.include?(':')

        pattern = normalize_path(path).gsub(%r{:[^/]+}) do |match|
          param_name = match[1..]
          "(?<#{param_name}>[^\/]+)"
        end

        Regexp.new("^#{pattern}$")
      end

      def path_match?(request_path)
        return request_path == @path unless @params_pattern

        request_path.match?(@params_pattern)
      end
    end
  end
end
