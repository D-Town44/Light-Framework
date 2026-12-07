defmodule Light.Activity do
  @moduledoc """
  An activity is the smallest unit of business logic: write to a table,
  transform a map or struct, format data.

  Activities live in the `activities` app, with one folder per database table:

      apps/activities/lib/activities/
        users/
          create_user.ex      # Activities.Users.CreateUser
          normalize_email.ex  # Activities.Users.NormalizeEmail
        orders/
          mark_cancelled.ex   # Activities.Orders.MarkCancelled

  Each activity module does one thing and exposes it as `run/1` (or `run/2`),
  returning `{:ok, result}` / `{:error, reason}` when it can fail. Activities do
  not call other activities or workflows: composing steps is the workflow's job.

      defmodule Activities.Users.CreateUser do
        use Light.Activity

        alias SharedDB.Repo
        alias SharedDB.Schemas.User

        def run(attrs) do
          %User{}
          |> User.changeset(attrs)
          |> Repo.insert()
        end
      end
  """

  defmacro __using__(_opts) do
    Light.__layer_quote__(:activity)
  end
end
