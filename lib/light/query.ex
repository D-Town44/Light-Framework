defmodule Light.Query do
  @moduledoc """
  A query reads from a data store and never writes.

  Queries live in the `queries` app, with one folder per database table:

      apps/queries/lib/queries/
        users/
          get_user.ex            # Queries.Users.GetUser
          get_user_by_email.ex   # Queries.Users.GetUserByEmail

  The inbound API calls a query directly for read-only requests; workflows call
  queries to load what they need before acting.

      defmodule Queries.Users.GetUserByEmail do
        use Light.Query

        alias SharedDB.Repo
        alias SharedDB.Schemas.User

        def run(email), do: Repo.get_by(User, email: email)
      end
  """

  defmacro __using__(_opts) do
    Light.__layer_quote__(:query)
  end
end
