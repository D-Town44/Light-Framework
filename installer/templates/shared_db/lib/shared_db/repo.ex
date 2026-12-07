defmodule SharedDB.Repo do
  use Ecto.Repo,
    otp_app: :shared_db,
    adapter: Ecto.Adapters.Postgres
end
