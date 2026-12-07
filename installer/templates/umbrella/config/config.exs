# Configuration for every app in the umbrella. All apps share it, along with
# their dependencies.
import Config
<%= if @db do %>
config :shared_db,
  ecto_repos: [SharedDB.Repo],
  generators: [binary_id: true]

config :shared_db, SharedDB.Repo,
  migration_primary_key: [type: :binary_id],
  migration_foreign_key: [type: :binary_id],
  migration_timestamps: [type: :utc_datetime_usec]
<% end %><%= if @phx do %>
config :<%= @api_app %>, <%= @api_module %>.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: <%= @api_module %>.ErrorJSON],
    layout: false
  ]

config :phoenix, :json_library, Jason
<% end %><%= if @example_client do %>
config :example_client, base_url: "https://api.example.com"
<% end %>
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Environment-specific configuration overrides the above.
import_config "#{config_env()}.exs"
