import Config

# Read at boot, including in releases. Secrets and anything that differs per
# deployment come from the environment here.
<%= if @phx do %>if System.get_env("PHX_SERVER") do
  config :<%= @api_app %>, <%= @api_module %>.Endpoint, server: true
end
<% end %>
<%= if @db or @phx or @example_client do %>if config_env() == :prod do<%= if @db do %>
  database_url =
    System.get_env("DATABASE_URL") ||
      raise """
      environment variable DATABASE_URL is missing.
      For example: ecto://USER:PASS@HOST/DATABASE
      """

  config :shared_db, SharedDB.Repo,
    url: database_url,
    pool_size: String.to_integer(System.get_env("POOL_SIZE") || "10")
<% end %><%= if @phx do %>
  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  host = System.get_env("PHX_HOST") || "example.com"
  port = String.to_integer(System.get_env("PORT") || "4000")

  config :<%= @api_app %>, <%= @api_module %>.Endpoint,
    url: [host: host, port: 443, scheme: "https"],
    http: [ip: {0, 0, 0, 0, 0, 0, 0, 0}, port: port],
    secret_key_base: secret_key_base

  config :<%= @api_app %>,
         :api_token,
         System.get_env("API_TOKEN") ||
           raise("environment variable API_TOKEN is missing.")
<% end %><%= if @example_client do %>
  if base_url = System.get_env("EXAMPLE_CLIENT_BASE_URL") do
    config :example_client, base_url: base_url
  end
<% end %>end
<% end %>