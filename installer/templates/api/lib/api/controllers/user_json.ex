defmodule <%= @api_module %>.UserJSON do
  @moduledoc false

  def show(%{user: user}) do
    %{data: data(user)}
  end
<%= if @db do %>
  defp data(user) do
    %{id: user.id, email: user.email, name: user.name}
  end<% else %>
  defp data(user) do
    %{email: user["email"], name: user["name"]}
  end<% end %>
end
