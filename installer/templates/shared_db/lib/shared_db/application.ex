defmodule SharedDB.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      SharedDB.Repo
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: SharedDB.Supervisor)
  end
end
