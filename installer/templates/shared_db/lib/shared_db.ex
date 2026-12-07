defmodule SharedDB do
  @moduledoc """
  What every layer shares about the data store<%= if @db do %>: `SharedDB.Repo`, the
  Ecto schemas in `SharedDB.Schemas`, and the migrations in `priv/repo/migrations`.

  Activities write through the Repo and queries read through it; nothing else
  touches it. Schemas hold fields and changesets, not business logic.

  Generate a migration from this app's directory with
  `mix ecto.gen.migration name_using_underscores`; never hand-write the
  timestamp in its filename.<% else %>.

  This project was generated without a database (`--no-db`). Put shared
  structs here, and the Repo, schemas and migrations once you add one.<% end %>
  """
end
