# frozen_string_literal: true

require "active_support/inflector"

module RuboCop
  module Cop
    module YukemuriStay
      class ParentResourceScope < Base
        PARENT_LOOKUP = "Load `%<parent>s` in the namespace's base controller or a shared concern."
        CHILD_LOOKUP = "Look up the record through `@%<parent>s.%<association>s`."
        RESTRICT_ON_SEND = %i[find find_by find_by! find_sole_by].freeze

        def_node_search :param_keys, <<~PATTERN
          (send (send nil? :params) {:expect :[] :require :fetch} ({sym str} $_) ...)
        PATTERN

        def on_def(node)
          with_parent_resource(node) do |parent|
            next unless node.method_name == :"set_#{parent}"

            add_offense(node.loc.name, message: format(PARENT_LOOKUP, parent:))
          end
        end

        def on_send(node)
          return unless node.receiver

          with_parent_resource(node) do |parent, resource|
            next if node.each_ancestor(:def).first&.method_name == :"set_#{parent}"

            if model_receiver(node).const_name == ActiveSupport::Inflector.singularize(resource)
              association = ActiveSupport::Inflector.underscore(resource)
              add_offense(node.loc.selector, message: format(CHILD_LOOKUP, parent:, association:))
            elsif uses_parent_id?(node, parent)
              add_offense(node.loc.selector, message: format(PARENT_LOOKUP, parent:))
            end
          end
        end

        private

        def with_parent_resource(node)
          name = node.each_ancestor(:class).first&.body&.parent_module_name
          return unless name&.end_with?("Controller")

          namespace, _, controller = name.rpartition("::")
          parent = cop_config.fetch("ParentResources", {})[namespace]
          return if !parent || controller == "BaseController"

          yield parent, controller.delete_suffix("Controller")
        end

        def uses_parent_id?(node, parent)
          node.arguments.any? do |argument|
            param_keys(argument).any? { |key| key.to_s == "#{parent}_id" }
          end
        end

        def model_receiver(call)
          receiver = call.receiver
          receiver = receiver.receiver while receiver.send_type? && receiver.receiver
          receiver
        end
      end
    end
  end
end
