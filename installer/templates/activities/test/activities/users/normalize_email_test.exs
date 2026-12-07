defmodule Activities.Users.NormalizeEmailTest do
  use ExUnit.Case, async: true

  alias Activities.Users.NormalizeEmail

  test "trims and lowercases the email, keeping the other params" do
    assert NormalizeEmail.run(%{"email" => "  Ada@Example.COM ", "name" => "Ada"}) ==
             {:ok, %{"email" => "ada@example.com", "name" => "Ada"}}
  end

  test "requires an email" do
    assert NormalizeEmail.run(%{"name" => "Ada"}) == {:error, :email_required}
    assert NormalizeEmail.run(%{"email" => ""}) == {:error, :email_required}
  end
end
