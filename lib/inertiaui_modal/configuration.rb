# frozen_string_literal: true

module InertiauiModal
  class Configuration
    # Automatically include InertiauiModal::Controller into ActionController::Base.
    attr_accessor :auto_include

    # Append X-InertiaUI-Modal and X-InertiaUI-Modal-Base-Url to the Vary response
    # header on modal responses so HTTP caches do not serve a modal payload across
    # different base URLs or modal/non-modal variants.
    attr_accessor :vary_headers

    def initialize
      @auto_include = true
      @vary_headers = true
    end
  end
end
