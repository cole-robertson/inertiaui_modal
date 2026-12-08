# frozen_string_literal: true

require "rspec/matchers"
require "inertia_rails/rspec"
require "inertiaui_modal/testing"

RSpec.configure do |config|
  config.include InertiauiModal::Testing::Helpers
end

RSpec::Matchers.define :be_inertia_modal do
  match do |actual|
    @result = InertiauiModal::Testing::Assertions.validate_modal(actual)
    @result[:passed]
  end

  failure_message { @result[:message] }
  failure_message_when_negated { @result[:negated_message] }
end

RSpec::Matchers.define :render_modal do |component = nil, base_url: InertiauiModal::Testing::UNSPECIFIED, replace: InertiauiModal::Testing::UNSPECIFIED|
  match do |actual|
    @result = InertiauiModal::Testing::Assertions.validate_modal(
      actual,
      component: component,
      base_url: base_url,
      replace: replace
    )
    @result[:passed]
  end

  failure_message { @result[:message] }
  failure_message_when_negated { @result[:negated_message] }
end

RSpec::Matchers.define :have_modal_base_url do |expected_base_url|
  match do |actual|
    @result = InertiauiModal::Testing::Assertions.validate_modal(actual, base_url: expected_base_url)
    @result[:passed]
  end

  failure_message { @result[:message] }
  failure_message_when_negated { @result[:negated_message] }
end

RSpec::Matchers.define :close_inertia_modal do |all: false, levels: 1, result: nil|
  match do |actual|
    @result = InertiauiModal::Testing::Assertions.validate_close_modal(
      actual,
      all: all,
      levels: levels,
      result: result
    )
    @result[:passed]
  end

  failure_message { @result[:message] }
  failure_message_when_negated { @result[:negated_message] }
end
