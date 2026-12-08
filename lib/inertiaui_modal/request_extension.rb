# frozen_string_literal: true

module InertiauiModal
  module RequestExtension
    # True when the client is fetching a modal page over an already-mounted page.
    def inertia_modal?
      headers[InertiauiModal::HEADER_MODAL].present?
    end

    # The modal identifier sent by `@inertiaui/modal-*`, or nil on non-modal requests.
    def inertia_modal_id
      headers[InertiauiModal::HEADER_MODAL].presence
    end

    # Validated same-origin path (with query string) from `X-InertiaUI-Modal-Base-Url`,
    # or nil when absent or rejected.
    def inertia_modal_base_url
      InertiauiModal::BaseUrl.normalize(self, headers[InertiauiModal::HEADER_BASE_URL], from_browser: true)
    end
  end
end
