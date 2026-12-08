# Changelog

## [0.1.1] - 2026-12-07

### Fixed
- Hook `InertiaRails::Renderer#page` instead of `build_page` so `_inertiaui_modal` injection works across all supported `inertia_rails` 3.11+ versions (not only 3.23+).
- Scope `HTTP_REFERER` rewriting to Inertia requests (`request.inertia?`) and skip self-referential paths on `GET`/`HEAD` requests to avoid self-redirect loops on non-mutation endpoints while preserving RESTful `PATCH`/`POST` validation redirects.
- Include `Referer` in `Vary` response headers on modal renders alongside `X-InertiaUI-Modal` and `X-InertiaUI-Modal-Base-Url`.

## [0.1.0] - 2026-12-07

### Added
- Initial InertiaUI Modal v4 (`@inertiaui/modal-react` / `@inertiaui/modal-vue` 4.x) backend support for Inertia Rails 3.11+.
- `render inertia_modal:` controller renderer with `base_url:` and `replace:` options, full support for `default_render`, hash shorthand, serializers, `use_inertia_instance_props`, and `config.prop_transformer` key-transformation safety.
- `close_modal` helper (supporting `all:`, `levels:`, `result:`) and `redirect_to ..., inertia: { close_modal: ... }` integration using native `flash.inertia[:_inertiaui_modal_close]`.
- Automatic same-origin `HTTP_REFERER` rewriting from `X-InertiaUI-Modal-Base-Url` so `redirect_back` and `redirect_back_or_to` return to the page beneath open modals.
- `request.inertia_modal?`, `request.inertia_modal_id`, `request.inertia_modal_base_url`, and `inertia_modal_request?` helpers for skipping heavy shell shared props via `inertia_share ..., unless: :inertia_modal_request?`.
- RSpec (`inertiaui_modal/rspec`) and Minitest (`inertiaui_modal/minitest`) helpers and matchers.
