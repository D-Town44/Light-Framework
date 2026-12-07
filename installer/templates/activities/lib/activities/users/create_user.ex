defmodule Activities.Users.CreateUser do
  @moduledoc """
  Inserts a row into the `users` table.
  """

  use Light.Activity

  alias SharedDB.Repo
  alias SharedDB.Schemas.User

  @doc "Returns `{:ok, user}` or `{:error, changeset}`."
  def run(attrs) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end
end
