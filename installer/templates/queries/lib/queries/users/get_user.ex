defmodule Queries.Users.GetUser do
  @moduledoc """
  Looks a user up by id.
  """

  use Light.Query

  alias SharedDB.Repo
  alias SharedDB.Schemas.User

  @doc "Returns the user, or `nil` when there is none (or `id` is not a UUID)."
  def run(id) do
    case Ecto.UUID.cast(id) do
      {:ok, uuid} -> Repo.get(User, uuid)
      :error -> nil
    end
  end
end
