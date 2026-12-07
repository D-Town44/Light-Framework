defmodule <%= @api_module %>.Endpoint do
  use Phoenix.Endpoint, otp_app: :<%= @api_app %>

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug <%= @api_module %>.Router
end
