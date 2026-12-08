# frozen_string_literal: true

require "active_support/concern"

module InertiauiModal
  module Controller
    extend ActiveSupport::Concern

    included do
      before_action :_apply_inertiaui_modal_referer
    end

    # True when this request is loading a modal page over an already-mounted base page.
    # Use with `inertia_share ..., unless: :inertia_modal_request?` to skip heavy shell props.
    def inertia_modal_request?
      request.inertia_modal?
    end

    # Instructs InertiaUI Modal v4 to close open modal(s) once the next Inertia response
    # lands (typically after a redirect), bypassing client-side unsaved-changes guards.
    #
    #   close_modal                              # close top modal
    #   close_modal(all: true)                   # close all open modals
    #   close_modal(levels: 2)                   # close top 2 modals
    #   close_modal(result: { id: @role.id })    # close top modal with a result payload
    #   close_modal(all: true, result: "done")   # close all modals with a result payload
    def close_modal(all: false, levels: 1, result: nil)
      count = Integer(levels)
      raise ArgumentError, "Closing modals needs at least one level, #{count} given." if count < 1

      if result.nil? && (all || count == 1)
        flash.inertia[InertiauiModal::CLOSE_FLASH] = all ? "all" : "top"
        return
      end

      payload = all ? { all: true } : { levels: count }
      payload[:result] = result unless result.nil?
      flash.inertia[InertiauiModal::CLOSE_FLASH] = payload
    end

    # Supports inline `redirect_to users_path, inertia: { close_modal: true }`
    # or `inertia: { close_modal: { all: true, result: ... } }`.
    def redirect_to(options = {}, response_options = {})
      if response_options.is_a?(Hash) &&
         response_options[:inertia].is_a?(Hash) &&
         response_options[:inertia].key?(:close_modal)
        response_options = response_options.dup
        inertia_options = response_options[:inertia].dup
        close_option = inertia_options.delete(:close_modal)
        response_options[:inertia] = inertia_options

        _apply_inertiaui_close_modal_option(close_option)
      end

      super(options, response_options)
    end

    private

    # Rewrites HTTP_REFERER to the validated same-origin X-InertiaUI-Modal-Base-Url on
    # Inertia requests so Rails' `redirect_back` and `redirect_back_or_to` return to
    # the page beneath open modals (including validation failure redirects on PATCH/POST).
    #
    # Preserves the original referer first so BaseUrl.resolve still inspects it as
    # priority (2) when X-InertiaUI-Modal-Base-Url is absent or rejected.
    # Skips self-referential paths on GET/HEAD to prevent redirect loops while still
    # allowing RESTful mutations (e.g. PATCH /sites/1 when baseUrl is /sites/1).
    def _apply_inertiaui_modal_referer
      @_inertiaui_modal_original_referer = request.referer
      return unless request.inertia?

      candidate = request.inertia_modal_base_url
      return unless candidate
      return if (request.get? || request.head?) && BaseUrl.points_to?(request, candidate)

      request.set_header("HTTP_REFERER", "#{request.base_url}#{candidate}")
    end

    def _apply_inertiaui_close_modal_option(option)
      case option
      when false, nil
        nil
      when true, "top", :top
        close_modal
      when "all", :all
        close_modal(all: true)
      when Integer
        close_modal(levels: option)
      when Hash
        opts = option.symbolize_keys
        close_modal(
          all: opts.fetch(:all, false),
          levels: opts.fetch(:levels, 1),
          result: opts[:result]
        )
      else
        raise ArgumentError, "Unsupported inertia: { close_modal: #{option.inspect} } option."
      end
    end
  end
end
