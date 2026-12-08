# frozen_string_literal: true

require "active_support"
require "active_support/core_ext/object/blank"
require "active_support/core_ext/hash/keys"
require "inertia_rails"

module InertiauiModal
  HEADER_MODAL = "X-InertiaUI-Modal"
  HEADER_BASE_URL = "X-InertiaUI-Modal-Base-Url"
  MODAL_PROP = :_inertiaui_modal
  CLOSE_FLASH = :_inertiaui_modal_close

  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end
end

require_relative "inertiaui_modal/version"
require_relative "inertiaui_modal/configuration"
require_relative "inertiaui_modal/base_url"
require_relative "inertiaui_modal/request_extension"
require_relative "inertiaui_modal/controller"
require_relative "inertiaui_modal/renderer"
require_relative "inertiaui_modal/railtie" if defined?(Rails::Railtie)
