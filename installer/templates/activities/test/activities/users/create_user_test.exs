defmodule Activities.Users.CreateUserTest do
  use SharedDB.DataCase, async: true

  alias Activities.Users.CreateUser

  test "inserts a user" do
    assert {:ok, user} = CreateUser.run(%{"email" => "ada@example.com", "name" => "Ada"})
    assert user.id
  end

  test "requires an email" do
    assert {:error, changeset} = CreateUser.run(%{"name" => "Ada"})
    assert "can't be blank" in errors_on(changeset).email
  end
end
