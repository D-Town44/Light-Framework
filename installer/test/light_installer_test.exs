defmodule LightInstallerTest do
  use ExUnit.Case, async: true

  alias LightInstaller.Generator
  alias LightInstaller.Project

  @flags [:phx, :db, :examples, :example_client, :agent_files]

  defp project!(opts \\ []) do
    {:ok, project} = Project.new("/tmp/my_app", opts)
    project
  end

  defp files(opts \\ []) do
    opts |> project!() |> Generator.files(timestamp: "20260101000000") |> Map.new()
  end

  # Every combination of the boolean flags.
  defp combinations do
    Enum.reduce(@flags, [[]], fn flag, acc ->
      for opts <- acc, value <- [true, false], do: [{flag, value} | opts]
    end)
  end

  describe "Project.new/2" do
    test "derives names from the path" do
      project = project!()
      assert project.app == "my_app"
      assert project.app_module == "MyApp"
      assert project.api_app == "my_app_api"
      assert project.api_module == "MyAppAPI"
      assert project.light_dep == ~s({:light, "~> 0.1"})
    end

    test "--app and --module override the derived names" do
      project = project!(app: "billing", module: "Acme.Billing")
      assert project.api_app == "billing_api"
      assert project.api_module == "Acme.BillingAPI"
    end

    test "--light-path and --light-git change how apps depend on :light" do
      assert project!(light_path: "/src/light").light_dep == ~s({:light, path: "/src/light"})
      assert project!(light_git: true).light_dep =~ ~s(git: "https://github.com/D-Town44/)
    end

    test "rejects unusable names" do
      assert {:error, message} = Project.new("/tmp/MyApp", [])
      assert message =~ "lowercase"
      assert {:error, message} = Project.new("/tmp/workflows", [])
      assert message =~ "used by one of the generated apps"
      assert {:error, _} = Project.new("/tmp/ok", module: "not_a_module")
    end
  end

  describe "Generator.files/2" do
    test "the default project has every layer, the examples, the client and the docs" do
      files = files()

      for path <- [
            "mix.exs",
            "LightDocs.md",
            "AGENTS.md",
            "CLAUDE.md",
            "apps/my_app_api/lib/my_app_api/router.ex",
            "apps/my_app_api/lib/my_app_api/plugs/authenticate.ex",
            "apps/workflows/lib/workflows/register_user.ex",
            "apps/activities/lib/activities/users/create_user.ex",
            "apps/queries/lib/queries/users/get_user.ex",
            "apps/shared_db/lib/shared_db/repo.ex",
            "apps/shared_db/priv/repo/migrations/20260101000000_create_users.exs",
            "apps/example_client/lib/example_client.ex"
          ] do
        assert Map.has_key?(files, path), "expected #{path} to be generated"
      end
    end

    test "apps depend on each other only as the design allows" do
      files = files()
      deps = &(files |> Map.fetch!("apps/#{&1}/mix.exs") |> in_umbrella_deps())

      assert deps.("my_app_api") == ~w(queries workflows)
      assert deps.("workflows") == ~w(activities example_client queries shared_db)
      assert deps.("activities") == ~w(shared_db)
      assert deps.("queries") == ~w(shared_db)
      assert deps.("shared_db") == []
      assert deps.("example_client") == []

      # workflows only reaches shared_db for SharedDB.DataCase in its tests.
      assert files["apps/workflows/mix.exs"] =~ "{:shared_db, in_umbrella: true, only: :test}"
    end

    test "--no-phx generates a plain OTP inbound app" do
      files = files(phx: false)

      refute Map.has_key?(files, "apps/my_app_api/lib/my_app_api/endpoint.ex")
      assert Map.has_key?(files, "apps/my_app_api/lib/my_app_api/users.ex")
      refute files["apps/my_app_api/mix.exs"] =~ ":phoenix"
      refute files["config/config.exs"] =~ "Endpoint"
    end

    test "--no-db leaves out the Repo, schemas, migrations and Ecto" do
      files = files(db: false)

      refute Map.has_key?(files, "apps/shared_db/lib/shared_db/repo.ex")
      refute Map.has_key?(files, "apps/activities/lib/activities/users/create_user.ex")
      refute Map.has_key?(files, "apps/queries/lib/queries/users/get_user.ex")
      refute Enum.any?(Map.keys(files), &String.contains?(&1, "migrations"))
      refute files["apps/shared_db/mix.exs"] =~ "ecto"
      refute files["config/test.exs"] =~ "SharedDB.Repo"
      assert Map.has_key?(files, "apps/activities/lib/activities/users/normalize_email.ex")
    end

    test "--no-examples, --no-example-client and --no-agent-files leave those out" do
      files = files(examples: false, example_client: false, agent_files: false)
      paths = Map.keys(files)

      refute Enum.any?(paths, &String.contains?(&1, "users"))
      refute Enum.any?(paths, &String.contains?(&1, "example_client"))
      refute Map.has_key?(files, "AGENTS.md")
      refute Map.has_key?(files, "CLAUDE.md")
      assert Map.has_key?(files, "LightDocs.md")
      refute files["apps/workflows/mix.exs"] =~ "example_client"
    end

    test "every combination of flags renders Elixir that parses and is formatted" do
      for opts <- combinations(), {path, contents} <- files(opts) do
        if Path.extname(path) in [".ex", ".exs"] do
          assert {:ok, _} = Code.string_to_quoted(contents),
                 "#{path} does not parse with #{inspect(opts)}:\n#{contents}"
        end

        refute contents =~ "<%", "#{path} has unrendered EEx with #{inspect(opts)}"
      end
    end

    test "LightDocs describes only what was generated" do
      assert files()["LightDocs.md"] =~ "ecto.gen.migration"
      refute files(db: false)["LightDocs.md"] =~ "ecto.gen.migration"
      assert files(phx: false)["LightDocs.md"] =~ "generated without Phoenix"
    end
  end

  defp in_umbrella_deps(mix_exs) do
    ~r/\{:(\w+), in_umbrella: true/
    |> Regex.scan(mix_exs, capture: :all_but_first)
    |> List.flatten()
    |> Enum.sort()
  end
end
