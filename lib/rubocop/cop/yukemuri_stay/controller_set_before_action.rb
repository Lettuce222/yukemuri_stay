# frozen_string_literal: true

module RuboCop
  module Cop
    module YukemuriStay
      class ControllerSetBeforeAction < Base
        include VisibilityHelp

        DIRECT_CALL = "Register `%<method>s` with `before_action` instead of calling it in an action."
        EXCEPT_OPTION = "Use `only:` to specify the actions for a `set_*` callback."

        def on_send(node)
          return if node.receiver && !node.receiver.self_type?

          if node.method?(:before_action)
            check_callback(node)
          elsif node.method_name.start_with?("set_") && !node.setter_method?
            check_direct_call(node)
          end
        end

        private

        def check_direct_call(node)
          action = node.each_ancestor(:def, :defs).first
          return unless action&.def_type? && node_visibility(action) == :public
          return if action.each_ancestor(:sclass).any?

          add_offense(node.loc.selector, message: format(DIRECT_CALL, method: node.method_name))
        end

        def check_callback(node)
          options = node.last_argument
          return unless options&.hash_type?
          return unless node.arguments.any? { |arg| set_callback?(arg) }

          options.pairs.each do |pair|
            add_offense(pair.key, message: EXCEPT_OPTION) if pair.key.sym_type? && pair.key.value == :except
          end
        end

        def set_callback?(arg)
          (arg.sym_type? || arg.str_type?) && arg.value.start_with?("set_")
        end
      end
    end
  end
end
