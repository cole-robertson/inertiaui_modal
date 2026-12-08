# InertiauiModal

InertiaUI Modal v4 backend support for [Inertia Rails](https://inertia-rails.dev), matching `@inertiaui/modal-react` and `@inertiaui/modal-vue` `4.x`.

## Requirements

- Ruby 3.1+
- Rails 7.1+
- `inertia_rails` 3.11+ (uses native `flash.inertia`)
- `@inertiaui/modal-react` or `@inertiaui/modal-vue` 4.x

## Installation

```bash
bundle add inertiaui_modal
```

Zero configuration is required — the Railtie automatically wires the `:inertia_modal` renderer, controller helpers, and `ActionDispatch::Request` extensions.

## Usage

### Rendering a modal

```ruby
class UsersController < ApplicationController
  def edit
    render inertia_modal: "users/edit",
           props: { user: @user.as_json },
           base_url: users_path
  end
end
```

Supports all `render inertia:` forms (`render inertia_modal: { user: @user }, base_url: users_path`, `render inertia_modal: true, base_url: users_path`, serializer objects, `use_inertia_instance_props`, `replace: true`, and `config.prop_transformer` camelCase apps).

### Closing modals from the server

```ruby
def update
  if @user.update(user_params)
    close_modal
    redirect_to users_path, notice: "User updated"
  else
    # HTTP_REFERER is rewritten to the validated same-origin X-InertiaUI-Modal-Base-Url
    # so validation failures return to the page beneath the modal while keeping it open.
    redirect_back_or_to edit_user_path(@user), inertia: { errors: @user.errors }
  end
end
```

Supported `close_modal` signatures:

```ruby
close_modal                              # close top modal
close_modal(all: true)                   # close all open modals
close_modal(levels: 2)                   # close top 2 modals
close_modal(result: { id: @role.id })    # close top modal with result payload
close_modal(all: true, result: "done")   # close all modals with result payload
close_modal(levels: 2, result: { id: 1 })

# Or inline on redirect_to / redirect_back_or_to:
redirect_to users_path, inertia: { close_modal: true }
redirect_to users_path, inertia: { close_modal: { all: true, result: "done" } }
```

### Skipping heavy shell props on modal requests

```ruby
class InertiaController < ApplicationController
  inertia_share nav_sites: -> { load_nav_sites }, unless: :inertia_modal_request?
  inertia_share unread_count: -> { Notification.unread.count }, unless: :inertia_modal_request?
end
```

`request.inertia_modal?`, `request.inertia_modal_id`, and `request.inertia_modal_base_url` are also available.

### Configuration (optional)

```ruby
# config/initializers/inertiaui_modal.rb
InertiauiModal.configure do |config|
  config.auto_include = true  # include InertiauiModal::Controller into ActionController::Base
  config.vary_headers = true  # append X-InertiaUI-Modal & X-InertiaUI-Modal-Base-Url to Vary on modal responses
end
```

## Testing

### RSpec

```ruby
# spec/rails_helper.rb
require "inertia_rails/rspec"
require "inertiaui_modal/rspec"

RSpec.describe "Users", type: :request do
  it "renders the edit modal" do
    get edit_user_path(user), headers: inertia_modal_headers(base_url: users_path)

    expect(inertia).to be_inertia_modal
    expect(inertia).to render_modal("users/edit", base_url: users_path)
  end

  it "closes the modal on update" do
    patch user_path(user), params: { name: "Ada" }, headers: inertia_modal_headers(base_url: users_path)

    expect(response).to close_inertia_modal
  end
end
```

### Minitest

```ruby
# test/test_helper.rb
require "inertia_rails/minitest"
require "inertiaui_modal/minitest"

class UsersTest < ActionDispatch::IntegrationTest
  test "renders edit modal" do
    get edit_user_path(user), headers: inertia_modal_headers(base_url: users_path)
    assert_inertia_modal "users/edit", base_url: users_path
  end

  test "closes modal on update" do
    patch user_path(user), params: { name: "Ada" }, headers: inertia_modal_headers(base_url: users_path)
    assert_closes_inertia_modal
  end
end
```

## License

MIT
