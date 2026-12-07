defmodule LightInstaller.IntegrationTest do
  @moduledoc """
  Generates real projects and runs their full precommit: deps, compile with
  warnings as errors, format, credo and every app's tests.

  Slow and needs Hex plus (for --db projects) Postgres on localhost with the
  postgres/postgres user, so it is excluded by default:

      mix test --only integration
  """

  use ExUnit.Case, async: false

  @moduletag :integration
  @moduletag timeout: :infinity

  @light_path Path.expand("../..", __DIR__)

  @variants [
    full: [],
    minimal: ~w(--no-phx --no-db --no-example-client --no-examples --no-agent-files),
    phx_no_db: ~w(--no-db),
    db_no_phx: ~w(--no-phx --no-example-client)
  ]

  setup_all do
    root = Path.join(System.tmp_dir!(), "light_integration_#{System.unique_integer([:positive])}")
    File.mkdir_p!(root)
    on_exit(fn -> File.rm_rf!(root) end)
    %{root: root}
  end

  for {name, flags} <- @variants do
    @tag variant: name
    test "a #{name} project passes its own precommit", %{root: root} do
      app = "light_#{unquote(name)}"
      path = Path.join(root, app)

      Mix.Tasks.Light.Install.run(
        [path, "--no-install", "--light-path", @light_path] ++ unquote(flags)
      )

      mix!(path, ["deps.get"])
      mix!(path, ["format", "--check-formatted"])
      mix!(path, ["precommit"])
    end
  end

  defp mix!(path, args) do
    {output, status} =
      System.cmd("mix", args,
        cd: path,
        stderr_to_stdout: true,
        env: [{"MIX_ENV", nil}]
      )

    assert status == 0, "mix #{Enum.join(args, " ")} failed in #{path}:\n#{output}"
  end
end
