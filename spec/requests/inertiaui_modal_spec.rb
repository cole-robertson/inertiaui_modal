# frozen_string_literal: true

require "spec_helper"

RSpec.describe "InertiauiModal", type: :request do
  let(:inertia_headers) do
    { "X-Inertia" => "true", "X-Inertia-Version" => InertiaRails.configuration.version.to_s }
  end

  describe "render inertia_modal:" do
    it "falls back to explicit base_url on a direct URL visit" do
      get edit_site_path(1), headers: inertia_headers

      expect(response).to have_http_status(:ok)
      expect(inertia).to be_inertia_modal
      expect(inertia).to render_modal("sites/edit", base_url: "/sites/1", replace: false)
      expect(inertia).to have_modal_base_url("/sites/1")
      expect(inertia.props[:_inertiaui_modal]).to eq({ "baseUrl" => "/sites/1", "replace" => false })
      expect(inertia.props[:site_id]).to eq("1")
    end

    it "uses a valid same-origin X-InertiaUI-Modal-Base-Url header with raw bracket query params" do
      get edit_site_path(1),
          headers: inertia_modal_headers(base_url: "/sites/1?filters[]=open&filters[]=pending")

      expect(inertia).to render_modal("sites/edit", base_url: "/sites/1?filters[]=open&filters[]=pending")
    end

    it "normalizes a valid same-origin absolute X-InertiaUI-Modal-Base-Url header" do
      get new_site_path,
          headers: inertia_modal_headers(base_url: "http://www.example.com/sites?tab=active")

      expect(inertia).to render_modal("sites/new", base_url: "/sites?tab=active")
    end

    it "rejects malicious X-InertiaUI-Modal-Base-Url headers and falls back to explicit base_url" do
      %w[
        https://evil.example/sites
        //evil.example/sites
        /\\evil.example/sites
        http://www.example.com:9999/sites
        javascript:alert(1)
      ].each do |bad|
        get new_site_path, headers: inertia_modal_headers(base_url: bad)
        expect(inertia).to have_modal_base_url("/sites")
      end
    end

    it "uses same-origin Referer on Inertia visits when X-InertiaUI-Modal-Base-Url is absent" do
      get new_site_path, headers: inertia_headers.merge("Referer" => "http://www.example.com/sites/1")

      expect(inertia).to have_modal_base_url("/sites/1")
    end

    it "ignores Referer on non-Inertia direct visits" do
      get new_site_path, headers: { "Referer" => "http://www.example.com/sites/1" }

      expect(response).to have_http_status(:ok)
      expect(inertia).to render_modal("sites/new", base_url: "/sites")
    end

    it "skips self-referential X-InertiaUI-Modal-Base-Url and Referer" do
      get edit_site_path(1),
          headers: inertia_modal_headers(base_url: "/sites/1/edit")
            .merge("Referer" => "http://www.example.com/sites/1/edit")

      expect(inertia).to have_modal_base_url("/sites/1")
    end

    it "supports replace: true" do
      get replace_modal_sites_path, headers: inertia_modal_headers(base_url: "/sites")

      expect(inertia).to render_modal("sites/step2", base_url: "/sites", replace: true)
      expect(inertia.props[:_inertiaui_modal]).to eq({ "baseUrl" => "/sites", "replace" => true })
    end

    it "supports hash shorthand component resolution" do
      get hash_modal_sites_path, headers: inertia_headers

      expect(inertia).to render_modal("sites/hash_modal", base_url: "/sites")
      expect(inertia.props[:title]).to eq("Quick Create")
    end

    it "supports render inertia_modal: true with use_inertia_instance_props" do
      get "/sites/instance_props_modal", headers: inertia_headers

      expect(inertia).to render_modal("instance_props_sites/instance_props_modal", base_url: "/sites")
      expect(inertia.props[:site_name]).to eq("Instance Yard")
    end

    it "supports serializer objects passed as props" do
      get serializer_modal_sites_path, headers: inertia_headers

      expect(inertia).to render_modal("sites/serializer", base_url: "/sites")
      expect(inertia.props[:site_name]).to eq("Rail Yard")
      expect(inertia.props[:from_serializer]).to be(true)
    end

    it "preserves _inertiaui_modal and baseUrl keys under camelCase prop_transformer" do
      get "/sites/camel_modal", headers: inertia_headers

      expect(inertia).to be_inertia_modal
      expect(inertia).to render_modal("sites/camel", base_url: "/sites", replace: false)
      expect(inertia.props[:siteName]).to eq("Camel Yard")
      expect(inertia.props[:_inertiaui_modal]).to eq({ "baseUrl" => "/sites", "replace" => false })
    end

    it "allows explicit cross-origin fallback base_url from controller" do
      get external_base_modal_sites_path, headers: inertia_headers

      expect(inertia).to have_modal_base_url("https://docs.example.com/guide")
    end

    it "appends X-InertiaUI-Modal, X-InertiaUI-Modal-Base-Url, and Referer to Vary" do
      get edit_site_path(1), headers: inertia_headers

      vary = response.headers["Vary"].split(",").map(&:strip)
      expect(vary).to include("X-Inertia", "X-InertiaUI-Modal", "X-InertiaUI-Modal-Base-Url", "Referer")
    end

    it "does not mark ordinary render inertia: responses as modals" do
      get plain_page_sites_path, headers: inertia_headers

      expect(inertia).not_to be_inertia_modal
      expect(inertia.props).not_to have_key(:_inertiaui_modal)
    end
  end

  describe "close_modal and redirect_to inertia: { close_modal: ... }" do
    it "flashes 'top' on close_modal" do
      patch site_path(1),
            params: { name: "Updated Yard" },
            headers: inertia_modal_headers(base_url: "/sites/1")

      expect(response).to redirect_to(site_url(1))
      expect(response).to close_inertia_modal
      expect(flash.inertia[:_inertiaui_modal_close]).to eq("top")
    end

    it "supports redirect_to ..., inertia: { close_modal: true }" do
      post close_with_redirect_option_sites_path, headers: inertia_headers

      expect(response).to redirect_to(sites_url)
      expect(response).to close_inertia_modal
    end

    it "supports redirect_to ..., inertia: { close_modal: { all: true, result: ... } }" do
      post close_all_with_result_sites_path, headers: inertia_headers

      expect(response).to close_inertia_modal(all: true, result: { saved: true })
    end

    it "supports multi-level closes with result payloads" do
      post close_levels_with_result_sites_path, headers: inertia_headers

      expect(response).to close_inertia_modal(levels: 2, result: { id: 42 })
    end

    it "raises ArgumentError when levels < 1" do
      expect {
        post close_invalid_levels_sites_path, headers: inertia_headers
      }.to raise_error(ArgumentError, /at least one level/)
    end
  end

  describe "HTTP_REFERER rewriting for redirect_back_or_to" do
    it "redirects validation errors back to X-InertiaUI-Modal-Base-Url even when request.path equals baseUrl (RESTful PATCH)" do
      patch site_path(1),
            params: { name: "" },
            headers: inertia_headers.merge(
              "Referer" => "http://www.example.com/sites/1/edit",
              "X-InertiaUI-Modal-Base-Url" => "/sites/1"
            )

      expect(response).to redirect_to(site_url(1))
      expect(response).not_to close_inertia_modal
      expect(flash.inertia[:_inertiaui_modal_close]).to be_nil
    end

    it "ignores cross-origin X-InertiaUI-Modal-Base-Url on redirect_back_or_to" do
      patch site_path(1),
            params: { name: "" },
            headers: inertia_headers.merge(
              "X-InertiaUI-Modal-Base-Url" => "https://evil.example/hijack"
            )

      expect(response).to redirect_to(edit_site_url(1))
    end

    it "does not rewrite HTTP_REFERER on non-Inertia requests" do
      get bounce_back_sites_path,
          headers: {
            "Referer" => "http://www.example.com/sites/1",
            "X-InertiaUI-Modal-Base-Url" => "/sites/2"
          }

      expect(response).to redirect_to("http://www.example.com/sites/1")
    end

    it "skips self-referential X-InertiaUI-Modal-Base-Url on GET/HEAD requests" do
      get bounce_back_sites_path,
          headers: inertia_headers.merge(
            "Referer" => "http://www.example.com/sites/1",
            "X-InertiaUI-Modal-Base-Url" => bounce_back_sites_path
          )

      expect(response).to redirect_to("http://www.example.com/sites/1")
    end
  end

  describe "request.inertia_modal? and shared props optimization" do
    it "skips shared props guarded with unless: :inertia_modal_request? on modal requests" do
      get edit_site_path(1), headers: inertia_modal_headers(base_url: "/sites/1")

      expect(inertia.props[:app_name]).to eq("Rebulk")
      expect(inertia.props).not_to have_key(:nav_sites)
      expect(inertia.props).not_to have_key(:unread_count)
    end

    it "includes full shared props on direct URL visits without X-InertiaUI-Modal" do
      get edit_site_path(1), headers: inertia_headers

      expect(inertia.props[:app_name]).to eq("Rebulk")
      expect(inertia.props[:nav_sites]).to eq([{ "id" => 1, "name" => "Yard A" }])
      expect(inertia.props[:unread_count]).to eq(3)
    end
  end
end
