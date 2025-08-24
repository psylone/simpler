module Simpler
  class Router
    class Route
      attr_reader :controller, :action

      def initialize(method, path, controller, action)
        @method = method
        @path = path
        @controller = controller
        @action = action
        @pattern = compile_path_pattern(path)
      end

      def match?(method, path)
        @method == method && path.match(@pattern)
      end

      def extract_params(path)
        match = path.match(@pattern)
        match&.named_captures&.transform_keys(&:to_sym)
      end

      private

      def compile_path_pattern(path)
        segments = path.split('/').map do |segment|
          segment.start_with?(':') ? "(?<#{segment[1..]}>[^\/]+)" : segment
        end
        Regexp.new("^#{segments.join('/')}$")
      end
    end
  end
end
