# frozen_string_literal: true

require_relative "lib/inertiaui_modal/version"

Gem::Specification.new do |spec|
  spec.name = "inertiaui_modal"
  spec.version = InertiauiModal::VERSION
  spec.authors = ["Cole Robertson"]
  spec.email = ["cole@colerobertson.dev"]

  spec.summary = "InertiaUI Modal v4 backend support for Inertia Rails"
  spec.description = <<~DESC.strip
    Lightweight Rails integration for InertiaUI Modal v4 (@inertiaui/modal-react and
    @inertiaui/modal-vue 4.x). Adds the `render inertia_modal:` renderer, `close_modal`
    flash helper, same-origin base URL resolution, `HTTP_REFERER` rewriting for
    `redirect_back`, `request.inertia_modal?` detection, and RSpec/Minitest helpers.
  DESC
  spec.homepage = "https://github.com/cole-robertson/inertiaui_modal"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.glob("{lib}/**/*") + %w[LICENSE.txt README.md CHANGELOG.md]
  spec.require_paths = ["lib"]

  spec.add_dependency "activesupport", ">= 7.1", "< 9.0"
  spec.add_dependency "inertia_rails", ">= 3.11", "< 5.0"
  spec.add_dependency "railties", ">= 7.1", "< 9.0"
end
