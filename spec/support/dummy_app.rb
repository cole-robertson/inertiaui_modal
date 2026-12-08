# frozen_string_literal: true

require "action_controller/railtie"
require "inertia_rails"
require "inertiaui_modal"

module DummyApp
  class Application < Rails::Application
    config.root = File.expand_path("../..", __dir__)
    config.eager_load = false
    config.secret_key_base = "inertiaui-modal-test-secret-key-base-0123456789abcdef"
    config.hosts.clear
    config.consider_all_requests_local = true
    config.action_dispatch.show_exceptions = :none
    config.action_controller.allow_forgery_protection = false
    config.logger = Logger.new(File::NULL)
  end
end

DummyApp::Application.initialize!

InertiaRails.configure do |config|
  config.version = "1"
  config.layout = false
  config.always_include_errors_hash = true
end

DummyApp::Application.routes.draw do
  get "/sites/camel_modal", to: "camel_sites#camel_modal"
  get "/sites/instance_props_modal", to: "instance_props_sites#instance_props_modal"

  resources :sites, only: %i[index show new create edit update] do
    collection do
      get :hash_modal
      get :serializer_modal
      get :replace_modal
      get :plain_page
      get :external_base_modal
      get :bounce_back
      post :close_with_redirect_option
      post :close_all_with_result
      post :close_levels_with_result
      post :close_invalid_levels
    end
  end
  get "/sites/encoded/:name/edit", to: "sites#encoded_edit"
end

class SiteSerializer
  def initialize(site_name:)
    @site_name = site_name
  end

  def to_inertia
    { site_name: @site_name, from_serializer: true }
  end
end

class ApplicationController < ActionController::Base
  layout false

  inertia_share app_name: "Rebulk"
  inertia_share nav_sites: -> { [{ id: 1, name: "Yard A" }] }, unless: :inertia_modal_request?
  inertia_share unread_count: -> { 3 }, unless: :inertia_modal_request?
end

class SitesController < ApplicationController
  def index
    render inertia: "sites/index", props: { sites: [] }
  end

  def show
    render inertia: "sites/show", props: { id: params[:id] }
  end

  def new
    render inertia_modal: "sites/new", base_url: sites_path
  end

  def edit
    render inertia_modal: "sites/edit",
           props: { site_id: params[:id] },
           base_url: site_path(params[:id])
  end

  def update
    if params[:name].present?
      close_modal
      redirect_to site_path(params[:id]), notice: "Site updated"
    else
      redirect_back_or_to edit_site_path(params[:id]), inertia: { errors: { name: ["can't be blank"] } }
    end
  end

  def hash_modal
    render inertia_modal: { title: "Quick Create" }, base_url: sites_path
  end

  def replace_modal
    render inertia_modal: "sites/step2",
           props: { step: 2 },
           base_url: sites_path,
           replace: true
  end

  def serializer_modal
    render inertia_modal: "sites/serializer",
           props: SiteSerializer.new(site_name: "Rail Yard"),
           base_url: sites_path
  end

  def external_base_modal
    render inertia_modal: "sites/external", base_url: "https://docs.example.com/guide"
  end

  def bounce_back
    redirect_back_or_to sites_path
  end

  def encoded_edit
    render inertia_modal: "sites/edit", base_url: sites_path
  end

  def plain_page
    render inertia: "sites/plain", props: { ok: true }
  end

  def close_with_redirect_option
    redirect_to sites_path, inertia: { close_modal: true }
  end

  def close_all_with_result
    redirect_to sites_path, inertia: { close_modal: { all: true, result: { saved: true } } }
  end

  def close_levels_with_result
    close_modal(levels: 2, result: { id: 42 })
    redirect_to sites_path
  end

  def close_invalid_levels
    close_modal(levels: 0)
    redirect_to sites_path
  end
end

class CamelSitesController < ApplicationController
  inertia_config prop_transformer: ->(props:) { props.deep_transform_keys { |k| k.to_s.camelize(:lower) } }

  def camel_modal
    render inertia_modal: "sites/camel",
           props: { site_name: "Camel Yard" },
           base_url: sites_path
  end
end

class InstancePropsSitesController < ApplicationController
  use_inertia_instance_props

  def instance_props_modal
    @site_name = "Instance Yard"
    render inertia_modal: true, base_url: sites_path
  end
end
