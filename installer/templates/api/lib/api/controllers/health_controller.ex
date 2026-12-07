defmodule <%= @api_module %>.HealthController do
  use <%= @api_module %>, :controller

  def show(conn, _params) do
    json(conn, %{status: "ok"})
  end
end
