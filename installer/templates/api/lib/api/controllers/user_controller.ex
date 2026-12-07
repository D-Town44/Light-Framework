defmodule <%= @api_module %>.UserController do
  @moduledoc """
  Example controller. Each action passes the request's parameters to one
  workflow or query and renders the result; nothing else.
  """

  use <%= @api_module %>, :controller
<%= if @db do %>
  alias Queries.Users.GetUser<% end %>
  alias Workflows.RegisterUser

  action_fallback <%= @api_module %>.FallbackController

  def create(conn, params) do
    with {:ok, user} <- RegisterUser.run(Map.take(params, ["email", "name"])) do
      conn
      |> put_status(:created)
      |> render(:show, user: user)
    end
  end
<%= if @db do %>
  def show(conn, %{"id" => id}) do
    case GetUser.run(id) do
      nil -> {:error, :not_found}
      user -> render(conn, :show, user: user)
    end
  end
<% end %>end
