defmodule Queries.Users.GetUserTest do
  use SharedDB.DataCase, async: true

  alias Queries.Users.GetUser
  alias Queries.Users.GetUserByEmail
  alias SharedDB.Schemas.User

  setup do
    user =
      %User{}
      |> User.changeset(%{"email" => "ada@example.com", "name" => "Ada"})
      |> Repo.insert!()

    %{user: user}
  end

  test "GetUser finds a user by id", %{user: user} do
    assert GetUser.run(user.id).id == user.id
    assert GetUser.run(Ecto.UUID.generate()) == nil
    assert GetUser.run("not-a-uuid") == nil
  end

  test "GetUserByEmail finds a user by email, ignoring case", %{user: user} do
    assert GetUserByEmail.run("ADA@example.com").id == user.id
    assert GetUserByEmail.run("nobody@example.com") == nil
  end
end
