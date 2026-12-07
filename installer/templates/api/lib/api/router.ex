defmodule <%= @api_module %>.Router do
  use <%= @api_module %>, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authenticated do
    plug <%= @api_module %>.Plugs.Authenticate
  end

  scope "/api", <%= @api_module %> do
    pipe_through :api

    get "/health", HealthController, :show
  end
<%= if @examples do %>
  scope "/api", <%= @api_module %> do
    pipe_through [:api, :authenticated]

    post "/users", UserController, :create<%= if @db do %>
    get "/users/:id", UserController, :show<% end %>
  end
<% end %>end
