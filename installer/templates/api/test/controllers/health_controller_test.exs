defmodule <%= @api_module %>.HealthControllerTest do
  use <%= @api_module %>.ConnCase, async: true

  test "GET /api/health needs no authentication", %{conn: conn} do
    conn = get(conn, "/api/health")
    assert json_response(conn, 200) == %{"status" => "ok"}
  end
end
