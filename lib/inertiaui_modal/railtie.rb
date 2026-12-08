# frozen_string_literal: true

require "rails/railtie"

module InertiauiModal
  class Railtie < ::Rails::Railtie
    initializer "inertiaui_modal.request" do
      ActionDispatch::Request.include ::InertiauiModal::RequestExtension
    end

    initializer "inertiaui_modal.controller" do
      ActiveSupport.on_load(:action_controller_base) do
        include ::InertiauiModal::Controller if ::InertiauiModal.configuration.auto_include
      end
    end

    initializer "inertiaui_modal.renderer" do
      ActiveSupport.on_load(:action_controller) do
        ::InertiauiModal::Renderer.register!
      end
    end
  end
end
