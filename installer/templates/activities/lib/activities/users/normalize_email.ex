defmodule Activities.Users.NormalizeEmail do
  @moduledoc """
  Trims and lowercases the `"email"` in a user's params.
  """

  use Light.Activity

  @doc """
  Returns the params with the email normalized, or `{:error, :email_required}`
  when there is no email to normalize.
  """
  def run(%{"email" => email} = params) when is_binary(email) and email != "" do
    {:ok, %{params | "email" => email |> String.trim() |> String.downcase()}}
  end

  def run(_params), do: {:error, :email_required}
end
