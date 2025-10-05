module Simpler
  class Router
    class Route

      attr_reader :method, :path, :controller, :action

      def initialize(method, path, controller, action)
        @method = method
        @path = path
        @controller = controller
        @action = action
      end

      def match?(method, path) # Проверяем совпадение маршрута
        return false unless @method == method
        
        if @path.include?(':id')
          pattern = @path.gsub(':id', '(\d+)')
          path.match?(/^#{pattern}$/)
        else
          @path == path
        end
      end

      def extract_params(path) # Извлекаем параметры из маршрута
        return {} unless @path.include?(':id')
        
        pattern = @path.gsub(':id', '(\d+)')
        match = path.match(/^#{pattern}$/)
        
        if match
          { id: match[1] }
        else
          {}
        end
      end
    end
  end
end
