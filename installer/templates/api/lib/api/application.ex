defmodule <%= @api_module %>.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [<%= if @phx do %>
      <%= @api_module %>.Endpoint<% else %>
      # Start inbound consumers here, e.g. a Broadway pipeline reading from SQS.<% end %>
    ]

    opts = [strategy: :one_for_one, name: <%= @api_module %>.Supervisor]
    Supervisor.start_link(children, opts)
  end<%= if @phx do %>

  @impl true
  def config_change(changed, _new, removed) do
    <%= @api_module %>.Endpoint.config_change(changed, removed)
    :ok
  end<% end %>
end
