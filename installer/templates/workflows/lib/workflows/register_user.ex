defmodule Workflows.RegisterUser do
  @moduledoc """
  Registers a new user from string-keyed params (`"email"`, `"name"`).
  """

  use Light.Workflow
<%= if @db do %>
  alias Activities.Users.CreateUser<% end %>
  alias Activities.Users.NormalizeEmail

  @doc """
  Returns `{:ok, user}`, or `{:error, reason}` from the step that failed.
  """
  def run(params) do<%= if @db do %>
    with {:ok, params} <- NormalizeEmail.run(params),
         {:ok, user} <- CreateUser.run(params) do
      {:ok, user}
    end<% else %>
    # Add a step that stores the user once the project has a data store.
    with {:ok, params} <- NormalizeEmail.run(params) do
      {:ok, params}
    end<% end %>
  end
end
