[
  import_deps: [<%= if @phx do %>:phoenix<% end %>],
  inputs: ["*.{ex,exs}", "{config,lib,test}/**/*.{ex,exs}"]
]
