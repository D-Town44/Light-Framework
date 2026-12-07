defmodule <%= @api_module %>.UserControllerTest do
  use <%= @api_module %>.ConnCase, async: true

  describe "POST /api/users" do
    test "registers the user", %{conn: conn} do
      conn =
        conn
        |> authenticate()
        |> post("/api/users", %{"email" => "  Ada@Example.com ", "name" => "Ada"})

      assert %{"email" => "ada@example.com", "name" => "Ada"} = json_response(conn, 201)["data"]
    end

    test "is unprocessable without an email", %{conn: conn} do
      conn = conn |> authenticate() |> post("/api/users", %{"name" => "Ada"})
      assert json_response(conn, 422)["errors"]
    end

    test "is unauthorized without a token", %{conn: conn} do
      conn = post(conn, "/api/users", %{"email" => "ada@example.com"})
      assert json_response(conn, 401) == %{"errors" => %{"detail" => "Unauthorized"}}
    end
  end
<%= if @db do %>
  describe "GET /api/users/:id" do
    test "shows a registered user", %{conn: conn} do
      created =
        conn
        |> authenticate()
        |> post("/api/users", %{"email" => "ada@example.com", "name" => "Ada"})
        |> json_response(201)

      id = created["data"]["id"]

      conn = conn |> authenticate() |> get("/api/users/#{id}")
      assert %{"id" => ^id, "email" => "ada@example.com"} = json_response(conn, 200)["data"]
    end

    test "is not found for an unknown id", %{conn: conn} do
      conn = conn |> authenticate() |> get("/api/users/#{Ecto.UUID.generate()}")
      assert json_response(conn, 404)
    end
  end
<% end %>end
