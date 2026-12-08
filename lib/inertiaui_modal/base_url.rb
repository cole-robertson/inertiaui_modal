# frozen_string_literal: true

require "uri"

module InertiauiModal
  # Pure URL normalization and origin validation matching InertiaUI Modal v4
  # (php/BaseUrl.php and rust/src/base_url.rs).
  module BaseUrl
    CONTROL_CHARS = /[\r\n\t\0]/
    BACKSLASH_BEFORE_QUERY = /\A[^?#]*\\/
    ALLOWED_SCHEMES = %w[http https].freeze

    module_function

    # Resolves the modal's base URL in v4 priority order:
    # 1. Valid same-origin `X-InertiaUI-Modal-Base-Url` header (non-self).
    # 2. Valid same-origin `Referer` header when `X-Inertia` is present (non-self).
    # 3. Developer-provided `fallback` (`base_url:` argument, normalized if same-origin, non-self).
    def resolve(request, fallback: nil, original_referer: nil)
      referer = if request.headers["X-Inertia"].present?
        original_referer.nil? ? request.referer : original_referer
      end

      candidates = [
        [request.headers[InertiauiModal::HEADER_BASE_URL], true],
        [referer, true],
        [fallback, false]
      ]

      candidates.each do |candidate, from_browser|
        normalized = normalize(request, candidate, from_browser: from_browser)
        next if normalized.nil?
        next if points_to?(request, normalized)

        return normalized
      end

      nil
    end

    # Turns a URL into a path with its raw query string (preserving brackets like
    # `filters[]=1`), or returns nil when invalid or when a browser-supplied URL
    # points to another origin.
    def normalize(request, candidate, from_browser: true)
      return nil if candidate.nil?

      raw = candidate.to_s.strip
      return nil if raw.empty? || raw.match?(CONTROL_CHARS) || raw.match?(BACKSLASH_BEFORE_QUERY)

      without_fragment = raw.split("#", 2).first
      before_query, raw_query = without_fragment.split("?", 2)
      return nil if before_query.nil? || before_query.empty?

      # Protocol-relative URLs (e.g. "//evil.example/path") are rejected from browser headers.
      return nil if before_query.start_with?("//")

      uri = URI.parse(before_query)

      if uri.scheme || uri.host
        return nil unless ALLOWED_SCHEMES.include?(uri.scheme&.downcase)
        return nil unless uri.userinfo.nil?

        unless same_origin?(request, uri)
          return from_browser ? nil : raw
        end

        path = uri.path.to_s.empty? ? "/" : uri.path
      else
        return nil if from_browser && !before_query.start_with?("/")

        path = uri.path.to_s
        path = "/#{path.delete_prefix("/")}"
      end

      return nil unless path.start_with?("/") && !path.start_with?("//")

      raw_query && !raw_query.empty? ? "#{path}?#{raw_query}" : path
    rescue URI::InvalidURIError
      nil
    end

    # Returns true when `url` points to the same path as the current request.
    def points_to?(request, url)
      return false if url.nil?

      before_query = url.to_s.split("#", 2).first.split("?", 2).first
      return false if before_query.nil? || before_query.empty?

      path = if before_query.start_with?("/")
        before_query
      else
        uri = URI.parse(before_query)
        return false if (uri.scheme || uri.host) && !same_origin?(request, uri)

        uri.path
      end

      normalize_decoded_path(path) == normalize_decoded_path(request.path)
    rescue URI::InvalidURIError
      false
    end

    def same_origin?(request, uri)
      return false if uri.scheme.nil? || uri.host.nil?

      uri.scheme.casecmp?(request.scheme) &&
        uri.host.casecmp?(request.host) &&
        effective_port(uri) == request.port
    end

    def effective_port(uri)
      return uri.port if uri.port

      uri.scheme.casecmp?("https") ? 443 : 80
    end

    # Matches PHP's rawurldecode (percent-decoding without converting `+` to spaces)
    # and trims trailing slashes so `/users/` and `/users` compare equal.
    def normalize_decoded_path(path)
      decoded = path.to_s.gsub(/%([0-9A-Fa-f]{2})/) { Regexp.last_match(1).to_i(16).chr }
      decoded = decoded.dup.force_encoding(Encoding::UTF_8)
      decoded = path.to_s unless decoded.valid_encoding?

      normalized = decoded.sub(%r{/+\z}, "")
      normalized.empty? ? "/" : normalized
    end
  end
end
