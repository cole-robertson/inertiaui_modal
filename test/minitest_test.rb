# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"

require "minitest/autorun"
require_relative "../spec/support/dummy_app"
require "action_dispatch/testing/integration"
require "inertia_rails/minitest"
require "inertiaui_modal/minitest"

class InertiauiModalMinitest < ActionDispatch::IntegrationTest
  include DummyApp::Application.routes.url_helpers

  def app
    DummyApp::Application
  end

  def test_assert_and_refute_inertia_modal
    get edit_site_path(1), headers: inertia_modal_headers(base_url: "/sites/1")
    assert_response :ok
    assert_inertia_modal "sites/edit", base_url: "/sites/1", replace: false

    get plain_page_sites_path, headers: { "X-Inertia" => "true", "X-Inertia-Version" => "1" }
    assert_response :ok
    refute_inertia_modal
  end

  def test_assert_and_refute_closes_inertia_modal
    patch site_path(1), params: { name: "Valid" }, headers: inertia_modal_headers(base_url: "/sites/1")
    assert_redirected_to site_url(1)
    assert_closes_inertia_modal

    post close_all_with_result_sites_path, headers: { "X-Inertia" => "true", "X-Inertia-Version" => "1" }
    assert_closes_inertia_modal all: true, result: { saved: true }

    patch site_path(1), params: { name: "" }, headers: inertia_modal_headers(base_url: "/sites/1")
    assert_redirected_to site_url(1)
    refute_closes_inertia_modal
  end
end
