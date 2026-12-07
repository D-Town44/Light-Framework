defmodule <%= @api_module %>.Plugs.Authenticate do
  @moduledoc """
  Authenticates a request before it reaches a controller.

  This is a placeholder: it accepts a single shared bearer token, configured as
  `config :<%= @api_app %>, :api_token` (from the `API_TOKEN` environment
  variable in production). Replace it with your real scheme (verifying a JWT
  from your identity provider, say) and assign the caller to the connection
  for controllers to pass on to workflows.
  """

  @behaviour Plug

  import Plug.Conn

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    expected = Application.fetch_env!(:<%= @api_app %>, :api_token)

    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         true <- Plug.Crypto.secure_compare(token, expected) do
      conn
    else
      _ ->
        conn
        |> put_status(:unauthorized)
        |> Phoenix.Controller.json(%{errors: %{detail: "Unauthorized"}})
        |> halt()
    end
  end
end
