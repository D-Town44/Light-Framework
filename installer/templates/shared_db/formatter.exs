[
  import_deps: [<%= if @db do %>:ecto, :ecto_sql<% end %>],
  subdirectories: [<%= if @db do %>"priv/*/migrations"<% end %>],
  inputs: ["*.{ex,exs}", "{config,lib,test}/**/*.{ex,exs}"<%= if @db do %>, "priv/*/seeds.exs"<% end %>]
]
