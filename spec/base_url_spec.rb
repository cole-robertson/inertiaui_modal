# frozen_string_literal: true

require "spec_helper"

RSpec.describe InertiauiModal::BaseUrl do
  def build_request(path: "/sites/1/edit", scheme: "http", host: "www.example.com", port: 80, headers: {})
    env = Rack::MockRequest.env_for(
      "#{scheme}://#{host}:#{port}#{path}",
      headers.transform_keys { |k| "HTTP_#{k.upcase.tr('-', '_')}" }
    )
    ActionDispatch::Request.new(env)
  end

  describe ".normalize" do
    let(:request) { build_request }

    it "keeps relative paths and preserves raw query brackets" do
      expect(described_class.normalize(request, "/sites?filters[]=open&filters[]=pending"))
        .to eq("/sites?filters[]=open&filters[]=pending")
    end

    it "normalizes same-origin absolute URLs to path + query and strips fragments" do
      expect(described_class.normalize(request, "http://www.example.com/sites?tab=1#top"))
        .to eq("/sites?tab=1")
    end

    it "normalizes same-origin root URLs to '/'" do
      expect(described_class.normalize(request, "http://www.example.com")).to eq("/")
    end

    it "rejects cross-origin, port-mismatched, scheme-mismatched, protocol-relative, backslash, userinfo, and javascript URLs from browser" do
      bad_values = [
        "https://evil.example/sites",
        "http://evil.example/sites",
        "http://www.example.com:9999/sites",
        "https://www.example.com/sites",
        "//evil.example/sites",
        "//www.example.com/sites",
        "/\\evil.example/sites",
        "http://user:pass@www.example.com/sites",
        "javascript:alert(1)",
        "sites/relative-without-slash",
        "/sites\r\nX-Injected: 1",
        ""
      ]

      bad_values.each do |bad|
        expect(described_class.normalize(request, bad, from_browser: true)).to be_nil,
          "expected #{bad.inspect} to be rejected"
      end
    end

    it "allows explicit cross-origin URLs when from_browser is false" do
      expect(described_class.normalize(request, "https://docs.example.com/guide", from_browser: false))
        .to eq("https://docs.example.com/guide")
    end

    it "still rejects javascript: URLs even when from_browser is false" do
      expect(described_class.normalize(request, "javascript:alert(1)", from_browser: false)).to be_nil
    end
  end

  describe ".points_to?" do
    it "matches decoded paths while preserving '+' literally and ignoring trailing slashes" do
      request = build_request(path: "/sites/hello%20world+1/")
      expect(described_class.points_to?(request, "/sites/hello%20world+1")).to be(true)
      expect(described_class.points_to?(request, "/sites/hello world+1")).to be(true)
      expect(described_class.points_to?(request, "/sites/hello world 1")).to be(false)
    end
  end
end
