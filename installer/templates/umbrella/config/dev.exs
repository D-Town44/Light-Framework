import Config
<%= if @db do %>
config :shared_db, SharedDB.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "<%= @app %>_dev",
  stacktrace: true,
  show_sensitive_data_on_connection_error: true,
  pool_size: 10
<% end %><%= if @phx do %>
config :<%= @api_app %>, <%= @api_module %>.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: String.to_integer(System.get_env("PORT", "4000"))],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "<%= @dev_secret_key_base %>"

# Development token for the placeholder bearer-token check in
# <%= @api_module %>.Plugs.Authenticate.
config :<%= @api_app %>, :api_token, "dev-token"

config :phoenix, :plug_init_mode, :runtime
config :phoenix, :stacktrace_depth, 20
<% end %>
config :logger, :default_formatter, format: "[$level] $message\n"
