# frozen_string_literal: true

module InertiauiModal
  module Testing
    UNSPECIFIED = Object.new.freeze

    module Helpers
      def inertia_modal_headers(base_url: nil, modal_id: "test-modal", version: nil)
        headers = { "X-Inertia" => "true" }
        resolved_version = version.nil? ? InertiaRails.configuration.version : version
        headers["X-Inertia-Version"] = resolved_version.to_s if resolved_version.present?
        headers[InertiauiModal::HEADER_MODAL] = modal_id.to_s if modal_id.present?
        headers[InertiauiModal::HEADER_BASE_URL] = base_url.to_s if base_url.present?
        headers
      end
    end

    module Assertions
      module_function

      def validate_modal(inertia_response, component: nil, base_url: UNSPECIFIED, replace: UNSPECIFIED)
        if inertia_response.nil?
          return {
            passed: false,
            message: "expected an Inertia modal response, but no Inertia response was recorded",
            negated_message: "expected response not to be an Inertia modal"
          }
        end

        meta = inertia_response.props[InertiauiModal::MODAL_PROP]
        unless meta.is_a?(Hash)
          return {
            passed: false,
            message: "expected Inertia response to include #{InertiauiModal::MODAL_PROP.inspect} prop, got props keys: #{inertia_response.props.keys.inspect}",
            negated_message: "expected Inertia response not to be a modal"
          }
        end

        if !component.nil? && inertia_response.component != component
          return {
            passed: false,
            message: "expected Inertia modal component #{component.inspect}, got #{inertia_response.component.inspect}",
            negated_message: "expected Inertia modal not to render component #{component.inspect}"
          }
        end

        if base_url != UNSPECIFIED
          actual_base_url = meta[:baseUrl] || meta["baseUrl"]
          if actual_base_url != base_url
            return {
              passed: false,
              message: "expected Inertia modal baseUrl #{base_url.inspect}, got #{actual_base_url.inspect}",
              negated_message: "expected Inertia modal baseUrl not to equal #{base_url.inspect}"
            }
          end
        end

        if replace != UNSPECIFIED
          actual_replace = meta.key?(:replace) ? meta[:replace] : meta["replace"]
          if actual_replace != replace
            return {
              passed: false,
              message: "expected Inertia modal replace to be #{replace.inspect}, got #{actual_replace.inspect}",
              negated_message: "expected Inertia modal replace not to be #{replace.inspect}"
            }
          end
        end

        {
          passed: true,
          message: "",
          negated_message: "expected response not to match Inertia modal (#{ { component: component, base_url: base_url, replace: replace }.reject { |_, v| v == UNSPECIFIED || v.nil? }.inspect })"
        }
      end

      def validate_close_modal(target, all: false, levels: 1, result: nil)
        actual = extract_close_flash(target)
        expected = expected_close_payload(all: all, levels: levels, result: result)

        if normalize_value(actual) == normalize_value(expected)
          {
            passed: true,
            message: "",
            negated_message: "expected response not to close Inertia modal with #{expected.inspect}"
          }
        else
          {
            passed: false,
            message: "expected Inertia modal close flash #{expected.inspect}, got #{actual.inspect}",
            negated_message: "expected response not to close Inertia modal"
          }
        end
      end

      def expected_close_payload(all: false, levels: 1, result: nil)
        count = Integer(levels)
        raise ArgumentError, "Closing modals needs at least one level, #{count} given." if count < 1

        return all ? "all" : "top" if result.nil? && (all || count == 1)

        payload = all ? { all: true } : { levels: count }
        payload[:result] = result unless result.nil?
        payload
      end

      def extract_close_flash(target)
        if target.respond_to?(:request) && target.request.respond_to?(:flash)
          target.request.flash.inertia[InertiauiModal::CLOSE_FLASH]
        elsif target.respond_to?(:inertia) && target.inertia.respond_to?(:[])
          target.inertia[InertiauiModal::CLOSE_FLASH]
        elsif target.respond_to?(:flash) && target.flash.is_a?(Hash)
          target.flash[InertiauiModal::CLOSE_FLASH]
        end
      end

      def normalize_value(value)
        case value
        when Hash
          value.each_with_object({}) { |(k, v), acc| acc[k.to_s] = normalize_value(v) }
        when Array
          value.map { |v| normalize_value(v) }
        else
          value
        end
      end
    end
  end
end
