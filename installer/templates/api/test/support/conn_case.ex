defmodule <%= @api_module %>.ConnCase do
  @moduledoc """
  The test case for controller tests: a `conn`, the endpoint<%= if @db do %>,
  and a database sandbox per test<% end %>.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      @endpoint <%= @api_module %>.Endpoint

      import Plug.Conn
      import Phoenix.ConnTest
      import <%= @api_module %>.ConnCase
    end
  end

  setup <%= if @db do %>tags<% else %>_tags<% end %> do<%= if @db do %>
    SharedDB.DataCase.setup_sandbox(tags)<% end %>
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end

  @doc "Adds the bearer token `<%= @api_module %>.Plugs.Authenticate` expects."
  def authenticate(conn) do
    token = Application.fetch_env!(:<%= @api_app %>, :api_token)
    Plug.Conn.put_req_header(conn, "authorization", "Bearer " <> token)
  end
end
