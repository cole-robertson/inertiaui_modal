# frozen_string_literal: true

require "inertia_rails/minitest"
require "inertiaui_modal/testing"

module InertiauiModal
  module Minitest
    module Assertions
      include InertiauiModal::Testing::Helpers

      def assert_inertia_modal(component = nil, base_url: InertiauiModal::Testing::UNSPECIFIED, replace: InertiauiModal::Testing::UNSPECIFIED, message: nil)
        result = InertiauiModal::Testing::Assertions.validate_modal(
          inertia,
          component: component,
          base_url: base_url,
          replace: replace
        )
        assert result[:passed], message || result[:message]
      end

      def refute_inertia_modal(message: nil)
        result = InertiauiModal::Testing::Assertions.validate_modal(inertia)
        refute result[:passed], message || result[:negated_message]
      end

      def assert_closes_inertia_modal(all: false, levels: 1, result: nil, message: nil)
        target = respond_to?(:response) && response ? response : flash
        validation = InertiauiModal::Testing::Assertions.validate_close_modal(
          target,
          all: all,
          levels: levels,
          result: result
        )
        assert validation[:passed], message || validation[:message]
      end

      def refute_closes_inertia_modal(message: nil)
        target = respond_to?(:response) && response ? response : flash
        actual = InertiauiModal::Testing::Assertions.extract_close_flash(target)
        assert_nil actual, message || "expected response not to close Inertia modal, got #{actual.inspect}"
      end
    end
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include InertiauiModal::Minitest::Assertions
end
