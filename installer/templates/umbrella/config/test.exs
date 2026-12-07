import Config
<%= if @db do %>
# The MIX_TEST_PARTITION environment variable can be used to provide built-in
# test partitioning in CI environments.
config :shared_db, SharedDB.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "<%= @app %>_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2
<% end %><%= if @phx do %>
config :<%= @api_app %>, <%= @api_module %>.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "<%= @test_secret_key_base %>",
  server: false

config :<%= @api_app %>, :api_token, "test-token"

config :phoenix, :plug_init_mode, :runtime
<% end %><%= if @example_client do %>
# Route the example client's requests to Req.Test stubs instead of the network.
config :example_client, req_options: [plug: {Req.Test, ExampleClient}]
<% end %>
config :logger, level: :warning
