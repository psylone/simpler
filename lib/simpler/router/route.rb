module Simpler
  class Router
    class Route

      attr_reader :controller, :action, :route_params

      def initialize(method, path, controller, action)
        @method = method
        @path = path
        @controller = controller
        @action = action
        @route_params = {}

        @path_regex = path_to_regex(path)
      end

      def match?(method, path)
        return false unless @method == method

        match_data = @path_regex.match(path)
        if match_data
          @route_params = match_data.named_captures
          true
        else
          false
        end
      end

      private

      def path_to_regex(path)
        pattern = path.gsub(/:\w+/) { |match| "(?<#{match[1..-1]}>[^/]+)" }
        /^#{pattern}$/
      end

    end
  end
end
