defmodule SharedDB.DataCase do
  @moduledoc """
  The test case for tests that touch the database. Each test runs inside a
  sandboxed transaction that is rolled back when it ends.

  Every app's tests can `use SharedDB.DataCase`; pass `async: true` unless the
  test shares the database with another process it does not own.
  """

  use ExUnit.CaseTemplate

  alias Ecto.Adapters.SQL.Sandbox

  using do
    quote do
      alias SharedDB.Repo

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
      import SharedDB.DataCase
    end
  end

  setup tags do
    SharedDB.DataCase.setup_sandbox(tags)
    :ok
  end

  @doc "Checks a sandboxed connection out for the test."
  def setup_sandbox(tags) do
    pid = Sandbox.start_owner!(SharedDB.Repo, shared: not tags[:async])
    on_exit(fn -> Sandbox.stop_owner(pid) end)
  end

  @doc """
  Turns changeset errors into a map of messages:

      assert "can't be blank" in errors_on(changeset).email
  """
  def errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, opts} ->
      Regex.replace(~r"%{(\w+)}", message, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
