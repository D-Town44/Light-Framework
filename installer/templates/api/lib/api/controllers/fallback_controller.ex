defmodule <%= @api_module %>.FallbackController do
  @moduledoc """
  Translates the `{:error, reason}` a workflow or query returns into an HTTP
  response, so controller actions can stay a single `with`.
  """

  use <%= @api_module %>, :controller
<%= if @db do %>
  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    errors =
      Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
        Enum.reduce(opts, message, fn {key, value}, acc ->
          String.replace(acc, "%{#{key}}", to_string(value))
        end)
      end)

    conn
    |> put_status(:unprocessable_entity)
    |> json(%{errors: errors})
  end
<% end %>
  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: <%= @api_module %>.ErrorJSON)
    |> render(:"404")
  end

  def call(conn, {:error, reason}) when is_atom(reason) do
    conn
    |> put_status(:unprocessable_entity)
    |> json(%{errors: %{detail: to_string(reason)}})
  end
end
