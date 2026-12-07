defmodule Queries.Users.GetUserByEmail do
  @moduledoc """
  Looks a user up by email address.
  """

  use Light.Query

  alias SharedDB.Repo
  alias SharedDB.Schemas.User

  @doc "Returns the user, or `nil` when there is none."
  def run(email) when is_binary(email) do
    Repo.get_by(User, email: String.downcase(email))
  end
end
