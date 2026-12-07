defmodule Workflows.RegisterUserTest do
  use <%= if @db do %>SharedDB.DataCase<% else %>ExUnit.Case<% end %>, async: true

  alias Workflows.RegisterUser

  test "registers a user with a normalized email" do
    assert {:ok, user} = RegisterUser.run(%{"email" => " Ada@Example.COM ", "name" => "Ada"})
    assert <%= if @db do %>user.email<% else %>user["email"]<% end %> == "ada@example.com"
  end

  test "stops at the first failing step" do
    assert {:error, :email_required} = RegisterUser.run(%{"name" => "Ada"})
  end
<%= if @db do %>
  test "refuses a duplicate email" do
    assert {:ok, _} = RegisterUser.run(%{"email" => "ada@example.com"})
    assert {:error, changeset} = RegisterUser.run(%{"email" => "ADA@example.com"})
    assert "has already been taken" in errors_on(changeset).email
  end
<% end %>end
