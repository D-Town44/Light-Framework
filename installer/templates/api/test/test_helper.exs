ExUnit.start()
<%= if @db do %>Ecto.Adapters.SQL.Sandbox.mode(SharedDB.Repo, :manual)
<% end %>
