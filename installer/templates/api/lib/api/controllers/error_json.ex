defmodule <%= @api_module %>.ErrorJSON do
  @moduledoc """
  Renders error responses, e.g. `%{errors: %{detail: "Not Found"}}` for a 404.
  """

  def render(template, _assigns) do
    %{errors: %{detail: Phoenix.Controller.status_message_from_template(template)}}
  end
end
