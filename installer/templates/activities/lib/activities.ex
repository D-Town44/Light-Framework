defmodule Activities do
  @moduledoc """
  The smallest units of business logic: write to a table, transform a map or
  struct, format data.

  One folder per database table (`lib/activities/users/`), one module per
  activity (`Activities.Users.CreateUser`), entered through `run/1` and
  returning `{:ok, result}` or `{:error, reason}` when it can fail. Each module
  starts with `use Light.Activity`.
  """
end
