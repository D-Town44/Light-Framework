defmodule <%= @api_module %>.UsersTest do
  use <%= if @db do %>SharedDB.DataCase<% else %>ExUnit.Case<% end %>, async: true

  alias <%= @api_module %>.Users

  test "register/1 hands the params to the workflow" do
    assert {:ok, user} = Users.register(%{"email" => "Ada@Example.com", "name" => "Ada"})
    assert <%= if @db do %>user.email<% else %>user["email"]<% end %> == "ada@example.com"
  end
<%= if @db do %>
  test "get/1 finds a registered user" do
    {:ok, user} = Users.register(%{"email" => "ada@example.com", "name" => "Ada"})
    assert Users.get(user.id).id == user.id
  end
<% end %>end
