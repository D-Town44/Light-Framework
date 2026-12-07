defmodule <%= @api_module %> do
  @moduledoc """
  The inbound API: the layer that accepts requests from outside the system.

  Its job is to take a request in, authenticate it, and hand its parameters to
  a workflow (or, for a read-only call, to a query). It holds no business logic
  of its own.
<%= if @phx do %>
  Requests arrive over HTTP through `<%= @api_module %>.Endpoint` and
  `<%= @api_module %>.Router`. Other inbound channels (an SQS or event-bus
  consumer, say) belong here too, started from `<%= @api_module %>.Application`.
  """

  @doc false
  def controller do
    quote do
      use Phoenix.Controller, formats: [:json]

      import Plug.Conn
    end
  end

  @doc false
  def router do
    quote do
      use Phoenix.Router, helpers: false

      import Plug.Conn
      import Phoenix.Controller
    end
  end

  @doc """
  When used, dispatches to the appropriate controller or router definition.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
<% else %>
  Consumers (SQS, an event bus, a webhook receiver) are started from
  `<%= @api_module %>.Application` and call the public functions of this app,
  which pass the request on to a workflow or a query.
  """<% end %>
end
