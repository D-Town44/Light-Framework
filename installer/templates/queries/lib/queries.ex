defmodule Queries do
  @moduledoc """
  Reads from the data store. Queries never write.

  One folder per database table (`lib/queries/users/`), one module per query
  (`Queries.Users.GetUserByEmail`), entered through `run/1`. Each module starts
  with `use Light.Query`. The inbound API calls queries directly for read-only
  requests; workflows call them to load what they act on.
  """
end
