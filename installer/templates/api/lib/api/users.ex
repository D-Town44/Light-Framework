defmodule <%= @api_module %>.Users do
  @moduledoc """
  Example entry points for user requests. A consumer (an SQS handler, an
  event-bus subscriber) authenticates the message, then calls one of these,
  which hands the parameters to a workflow or a query.
  """
<%= if @db do %>
  alias Queries.Users.GetUser<% end %>
  alias Workflows.RegisterUser

  @doc "Registers a user from string-keyed params."
  def register(params), do: RegisterUser.run(params)
<%= if @db do %>
  @doc "Looks a user up by id; `nil` when there is none."
  def get(id), do: GetUser.run(id)
<% end %>end
