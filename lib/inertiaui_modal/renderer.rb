# frozen_string_literal: true

require "inertia_rails/renderer"

module InertiauiModal
  module Renderer
    VARY_HEADERS = [InertiauiModal::HEADER_MODAL, InertiauiModal::HEADER_BASE_URL, "Referer"].freeze

    # Injects `_inertiaui_modal` after `prop_transformer` and `BigIntegers.encode`
    # by hooking `InertiaRails::Renderer#page` (present across all InertiaRails 3.11+
    # releases, unlike `build_page` which was introduced in 3.23), so apps using
    # camelCase `prop_transformer`, serializer `props:`, or `use_inertia_instance_props`
    # never corrupt `_inertiaui_modal` or `baseUrl`.
    module RendererPatch
      private

      def page
        result = super
        meta = @controller.instance_variable_get(:@_inertiaui_modal_meta)
        if meta && !result[:props].key?(InertiauiModal::MODAL_PROP)
          result[:props] = result[:props].dup if result[:props].frozen?
          result[:props][InertiauiModal::MODAL_PROP] = meta
        end
        result
      end
    end

    class << self
      def register!
        install_renderer_patch!

        ActionController::Renderers.add :inertia_modal do |component, options|
          inertia_options = options.dup
          base_url = inertia_options.delete(:base_url)
          replace = inertia_options.delete(:replace)

          original_referer = instance_variable_defined?(:@_inertiaui_modal_original_referer) ?
            @_inertiaui_modal_original_referer : nil

          meta = {
            baseUrl: InertiauiModal::BaseUrl.resolve(
              request,
              fallback: base_url,
              original_referer: original_referer
            ),
            replace: !!replace
          }

          InertiauiModal::Renderer.append_vary_headers!(response) if InertiauiModal.configuration.vary_headers

          previous_meta = instance_variable_defined?(:@_inertiaui_modal_meta) ? @_inertiaui_modal_meta : nil
          @_inertiaui_modal_meta = meta
          begin
            render(**inertia_options, inertia: component)
          ensure
            @_inertiaui_modal_meta = previous_meta
          end
        end
      end

      def install_renderer_patch!
        return if @renderer_patch_installed

        InertiaRails::Renderer.prepend(RendererPatch)
        @renderer_patch_installed = true
      end

      def append_vary_headers!(response)
        existing = response.headers["Vary"].to_s.split(",").map(&:strip).reject(&:empty?)
        VARY_HEADERS.each do |header|
          existing << header if existing.none? { |value| value.casecmp?(header) }
        end
        response.headers["Vary"] = existing.join(", ")
      end
    end
  end
end
