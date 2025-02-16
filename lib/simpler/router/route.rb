module Simpler
  class Router
    class Route
      attr_reader :controller, :action, :params

      def initialize(method, path, controller, action)
        @method = method
        @path = path
        @controller = controller
        @action = action
        @params = {}
      end

      def match?(method, path)
        @method == method && path_check(path)
      end

      private

      def path_check(path)
        path_request = path.split("/").reject!(&:empty?)
        path_router = @path.split("/").reject!(&:empty?)

        return false if path_router.size != path_request.size

        path_router.each_with_index do |part_path , index|
          if param?(part_path)
            add_params(part_path, path_request[index])
          else
            return false unless part_path == path_request[index]
          end
        end
      end

      private

      def param?(param)
        param.start_with?(":")
      end

      def add_params(param, value)
        param = param.delete(":").to_sym.downcase
        @params[param] = value
      end
    end
  end
end
