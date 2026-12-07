defmodule Mix.Tasks.Light.Install do
  @shortdoc "Creates a new Light Framework project"

  @moduledoc """
  Creates a new Light Framework umbrella project.

      $ mix light.install PATH [options]

  The project is an umbrella with one app per layer:

      apps/
        <app>_api/       inbound API (Phoenix, unless --no-phx)
        workflows/       business-logic orchestration
        activities/      the smallest units of business logic
        queries/         reads from the data store
        shared_db/       Repo, schemas and migrations (Postgres, unless --no-db)
        example_client/  an outbound client (unless --no-example-client)

  with dependencies pointing one way: API -> Workflows, API -> Queries,
  Workflows -> Activities, Workflows -> Queries, Activities -> SharedDB,
  Queries -> SharedDB. It also writes `LightDocs.md`, the project's conventions
  for people and AI agents.

  ## Options

    * `--app NAME` - the OTP application name. Defaults to the last segment of PATH.
    * `--module NAME` - the base module name. Defaults to the camelized app name.
    * `--phx` / `--no-phx` - generate the inbound API as a Phoenix JSON API
      (default), or as a plain OTP app for consumers (SQS, event bus) you add yourself.
    * `--db` / `--no-db` - set up Postgres with Ecto in `shared_db` (default), or
      leave the data store out.
    * `--example-client` / `--no-example-client` - generate `apps/example_client`,
      an outbound HTTP client built on Req (default: included).
    * `--examples` / `--no-examples` - generate a working "register a user" slice
      through every layer, with tests (default: included).
    * `--agent-files` / `--no-agent-files` - write `AGENTS.md` and `CLAUDE.md`,
      which point AI agents at `LightDocs.md` (default: included).
    * `--install` / `--no-install` - fetch dependencies after generating. Asks
      when neither is given.
    * `--light-path PATH` - depend on a local checkout of Light instead of Hex.
    * `--light-git` - depend on Light's GitHub repository instead of Hex.
    * `--force` - overwrite existing files without asking.

  ## Examples

      $ mix light.install my_app
      $ mix light.install my_app --no-phx --no-example-client
      $ mix light.install ~/code/billing --app billing --module Billing --no-examples
  """

  use Mix.Task

  alias LightInstaller.Generator
  alias LightInstaller.Project

  @switches [
    app: :string,
    module: :string,
    phx: :boolean,
    db: :boolean,
    example_client: :boolean,
    examples: :boolean,
    agent_files: :boolean,
    install: :boolean,
    light_path: :string,
    light_git: :boolean,
    force: :boolean
  ]

  @impl Mix.Task
  def run(argv) do
    {opts, args} = OptionParser.parse!(argv, strict: @switches)

    path =
      case args do
        [path] ->
          path

        _ ->
          Mix.raise(
            "Expected exactly one PATH, got: #{inspect(args)}. Usage: mix light.install PATH"
          )
      end

    project =
      case Project.new(path, opts) do
        {:ok, project} -> project
        {:error, message} -> Mix.raise(message)
      end

    force = Keyword.get(opts, :force, false)

    unless force or empty_or_missing?(project.path) or
             Mix.shell().yes?("The directory #{project.path} already exists. Continue?") do
      Mix.raise("Aborted: #{project.path} already exists.")
    end

    Generator.generate(project, force: force)

    installed? =
      case Keyword.fetch(opts, :install) do
        {:ok, install?} -> install?
        :error -> Mix.shell().yes?("\nFetch and install dependencies?")
      end

    if installed?, do: install_deps(project)

    print_next_steps(project, installed?)
  end

  defp empty_or_missing?(path) do
    case File.ls(path) do
      {:ok, []} -> true
      {:ok, _} -> false
      {:error, _} -> true
    end
  end

  defp install_deps(project) do
    Mix.shell().info([:green, "* running ", :reset, "mix deps.get"])

    case Mix.shell().cmd("mix deps.get", cd: project.path) do
      0 -> :ok
      _ -> Mix.shell().error("mix deps.get failed; run it yourself once the problem is fixed.")
    end
  end

  defp print_next_steps(project, installed?) do
    steps =
      [
        "    $ cd #{Path.relative_to_cwd(project.path)}",
        unless(installed?, do: "    $ mix deps.get"),
        if(project.db, do: "    $ mix setup             # creates and migrates the database"),
        "    $ mix test",
        if(project.phx, do: "    $ iex -S mix phx.server  # http://localhost:4000/api/health")
      ]
      |> Enum.reject(&is_nil/1)

    Mix.shell().info("""

    Your Light project is ready. Next:

    #{Enum.join(steps, "\n")}

    Read LightDocs.md for where new code goes and why.
    """)
  end
end
