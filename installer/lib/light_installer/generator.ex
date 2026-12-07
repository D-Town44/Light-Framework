defmodule LightInstaller.Generator do
  @moduledoc """
  Renders the project templates for a `LightInstaller.Project`.

  Templates are read at compile time and embedded in this module, so the
  installer works from a Mix archive, where there is no `priv` directory to
  read them from at run time.
  """

  alias LightInstaller.Project

  @templates_root Path.expand("../../templates", __DIR__)

  # {template, destination, conditions}. Every condition must hold for the file
  # to be generated. In destinations, :api_app and :timestamp are substituted.
  @manifest [
    # Umbrella root
    {"umbrella/mix.exs", "mix.exs", []},
    {"umbrella/formatter.exs", ".formatter.exs", []},
    {"umbrella/gitignore", ".gitignore", []},
    {"umbrella/credo.exs", ".credo.exs", []},
    {"umbrella/README.md", "README.md", []},
    {"umbrella/LightDocs.md", "LightDocs.md", []},
    {"umbrella/AGENTS.md", "AGENTS.md", [:agent_files]},
    {"umbrella/CLAUDE.md", "CLAUDE.md", [:agent_files]},
    {"umbrella/config/config.exs", "config/config.exs", []},
    {"umbrella/config/dev.exs", "config/dev.exs", []},
    {"umbrella/config/test.exs", "config/test.exs", []},
    {"umbrella/config/prod.exs", "config/prod.exs", []},
    {"umbrella/config/runtime.exs", "config/runtime.exs", []},

    # Inbound API
    {"api/mix.exs", "apps/:api_app/mix.exs", []},
    {"api/formatter.exs", "apps/:api_app/.formatter.exs", []},
    {"api/lib/api.ex", "apps/:api_app/lib/:api_app.ex", []},
    {"api/lib/api/application.ex", "apps/:api_app/lib/:api_app/application.ex", []},
    {"api/lib/api/endpoint.ex", "apps/:api_app/lib/:api_app/endpoint.ex", [:phx]},
    {"api/lib/api/router.ex", "apps/:api_app/lib/:api_app/router.ex", [:phx]},
    {"api/lib/api/plugs/authenticate.ex", "apps/:api_app/lib/:api_app/plugs/authenticate.ex",
     [:phx]},
    {"api/lib/api/controllers/error_json.ex",
     "apps/:api_app/lib/:api_app/controllers/error_json.ex", [:phx]},
    {"api/lib/api/controllers/health_controller.ex",
     "apps/:api_app/lib/:api_app/controllers/health_controller.ex", [:phx]},
    {"api/lib/api/controllers/fallback_controller.ex",
     "apps/:api_app/lib/:api_app/controllers/fallback_controller.ex", [:phx, :examples]},
    {"api/lib/api/controllers/user_controller.ex",
     "apps/:api_app/lib/:api_app/controllers/user_controller.ex", [:phx, :examples]},
    {"api/lib/api/controllers/user_json.ex",
     "apps/:api_app/lib/:api_app/controllers/user_json.ex", [:phx, :examples]},
    {"api/lib/api/users.ex", "apps/:api_app/lib/:api_app/users.ex", [:no_phx, :examples]},
    {"api/test/test_helper.exs", "apps/:api_app/test/test_helper.exs", []},
    {"api/test/support/conn_case.ex", "apps/:api_app/test/support/conn_case.ex", [:phx]},
    {"api/test/controllers/health_controller_test.exs",
     "apps/:api_app/test/:api_app/controllers/health_controller_test.exs", [:phx]},
    {"api/test/controllers/user_controller_test.exs",
     "apps/:api_app/test/:api_app/controllers/user_controller_test.exs", [:phx, :examples]},
    {"api/test/users_test.exs", "apps/:api_app/test/:api_app/users_test.exs",
     [:no_phx, :examples]},

    # Workflows
    {"workflows/mix.exs", "apps/workflows/mix.exs", []},
    {"workflows/formatter.exs", "apps/workflows/.formatter.exs", []},
    {"workflows/lib/workflows.ex", "apps/workflows/lib/workflows.ex", []},
    {"workflows/lib/workflows/register_user.ex", "apps/workflows/lib/workflows/register_user.ex",
     [:examples]},
    {"workflows/test/test_helper.exs", "apps/workflows/test/test_helper.exs", []},
    {"workflows/test/workflows/register_user_test.exs",
     "apps/workflows/test/workflows/register_user_test.exs", [:examples]},

    # Activities
    {"activities/mix.exs", "apps/activities/mix.exs", []},
    {"activities/formatter.exs", "apps/activities/.formatter.exs", []},
    {"activities/lib/activities.ex", "apps/activities/lib/activities.ex", []},
    {"activities/lib/activities/users/normalize_email.ex",
     "apps/activities/lib/activities/users/normalize_email.ex", [:examples]},
    {"activities/lib/activities/users/create_user.ex",
     "apps/activities/lib/activities/users/create_user.ex", [:examples, :db]},
    {"activities/test/test_helper.exs", "apps/activities/test/test_helper.exs", []},
    {"activities/test/activities/users/normalize_email_test.exs",
     "apps/activities/test/activities/users/normalize_email_test.exs", [:examples]},
    {"activities/test/activities/users/create_user_test.exs",
     "apps/activities/test/activities/users/create_user_test.exs", [:examples, :db]},

    # Queries
    {"queries/mix.exs", "apps/queries/mix.exs", []},
    {"queries/formatter.exs", "apps/queries/.formatter.exs", []},
    {"queries/lib/queries.ex", "apps/queries/lib/queries.ex", []},
    {"queries/lib/queries/users/get_user.ex", "apps/queries/lib/queries/users/get_user.ex",
     [:examples, :db]},
    {"queries/lib/queries/users/get_user_by_email.ex",
     "apps/queries/lib/queries/users/get_user_by_email.ex", [:examples, :db]},
    {"queries/test/test_helper.exs", "apps/queries/test/test_helper.exs", []},
    {"queries/test/queries/users/get_user_test.exs",
     "apps/queries/test/queries/users/get_user_test.exs", [:examples, :db]},

    # SharedDB
    {"shared_db/mix.exs", "apps/shared_db/mix.exs", []},
    {"shared_db/formatter.exs", "apps/shared_db/.formatter.exs", []},
    {"shared_db/lib/shared_db.ex", "apps/shared_db/lib/shared_db.ex", []},
    {"shared_db/lib/shared_db/application.ex", "apps/shared_db/lib/shared_db/application.ex",
     [:db]},
    {"shared_db/lib/shared_db/repo.ex", "apps/shared_db/lib/shared_db/repo.ex", [:db]},
    {"shared_db/lib/shared_db/schemas/user.ex", "apps/shared_db/lib/shared_db/schemas/user.ex",
     [:db, :examples]},
    {"shared_db/priv/repo/migrations/formatter.exs",
     "apps/shared_db/priv/repo/migrations/.formatter.exs", [:db]},
    {"shared_db/priv/repo/migrations/create_users.exs",
     "apps/shared_db/priv/repo/migrations/:timestamp_create_users.exs", [:db, :examples]},
    {"shared_db/priv/repo/seeds.exs", "apps/shared_db/priv/repo/seeds.exs", [:db]},
    {"shared_db/test/test_helper.exs", "apps/shared_db/test/test_helper.exs", []},
    {"shared_db/test/support/data_case.ex", "apps/shared_db/test/support/data_case.ex", [:db]},

    # Example outbound client
    {"example_client/mix.exs", "apps/example_client/mix.exs", [:example_client]},
    {"example_client/formatter.exs", "apps/example_client/.formatter.exs", [:example_client]},
    {"example_client/lib/example_client.ex", "apps/example_client/lib/example_client.ex",
     [:example_client]},
    {"example_client/test/test_helper.exs", "apps/example_client/test/test_helper.exs",
     [:example_client]},
    {"example_client/test/example_client_test.exs",
     "apps/example_client/test/example_client_test.exs", [:example_client]}
  ]

  @templates (for {template, _destination, _conditions} <- @manifest, into: %{} do
                path = Path.join(@templates_root, template)
                Module.put_attribute(__MODULE__, :external_resource, path)
                {template, File.read!(path)}
              end)

  # DSL calls the generated code writes without parentheses. Formatting the
  # output with these keeps it identical to what `mix format` produces once the
  # project's dependencies (and their formatter configs) are installed.
  @locals_without_parens [
    action_fallback: 1,
    add: 2,
    add: 3,
    create: 1,
    field: 2,
    field: 3,
    get: 3,
    get: 4,
    pipe_through: 1,
    pipeline: 2,
    plug: 1,
    plug: 2,
    post: 3,
    post: 4,
    schema: 2,
    scope: 2,
    scope: 3,
    timestamps: 0,
    timestamps: 1
  ]

  @doc """
  Every file the project will contain, as `{relative_path, contents}`, in a
  stable order.
  """
  @spec files(Project.t(), keyword()) :: [{Path.t(), String.t()}]
  def files(%Project{} = project, opts \\ []) do
    assigns = assigns(project, opts)

    for {template, destination, conditions} <- @manifest,
        Enum.all?(conditions, &condition?(project, &1)) do
      {destination(destination, assigns), render(template, destination, assigns)}
    end
  end

  @doc """
  Writes the project's files under `project.path`. `force: true` overwrites
  existing files without asking.
  """
  @spec generate(Project.t(), keyword()) :: :ok
  def generate(%Project{} = project, opts \\ []) do
    for {relative, contents} <- files(project, opts) do
      Mix.Generator.create_file(Path.join(project.path, relative), contents,
        force: Keyword.get(opts, :force, false)
      )
    end

    :ok
  end

  defp condition?(project, :no_phx), do: not project.phx
  defp condition?(project, flag), do: Map.fetch!(project, flag)

  defp assigns(project, opts) do
    project
    |> Map.from_struct()
    |> Map.merge(%{
      timestamp: Keyword.get_lazy(opts, :timestamp, &timestamp/0),
      dev_secret_key_base: random_string(64),
      test_secret_key_base: random_string(64),
      signing_salt: random_string(8),
      elixir_requirement: "~> 1.15"
    })
    |> Map.to_list()
  end

  defp destination(destination, assigns) do
    destination
    |> String.replace(":api_app", Keyword.fetch!(assigns, :api_app))
    |> String.replace(":timestamp", Keyword.fetch!(assigns, :timestamp))
  end

  defp render(template, destination, assigns) do
    @templates
    |> Map.fetch!(template)
    |> EEx.eval_string([assigns: assigns], file: template)
    |> format(destination)
  end

  defp format(contents, destination) do
    if Path.extname(destination) in [".ex", ".exs"] do
      IO.iodata_to_binary([
        Code.format_string!(contents, locals_without_parens: @locals_without_parens),
        "\n"
      ])
    else
      contents
    end
  end

  defp timestamp do
    {{y, m, d}, {hh, mm, ss}} = :calendar.universal_time()

    [y, m, d, hh, mm, ss]
    |> Enum.map_join(fn n -> n |> Integer.to_string() |> String.pad_leading(2, "0") end)
  end

  defp random_string(length) do
    length
    |> :crypto.strong_rand_bytes()
    |> Base.encode64(padding: false)
    |> binary_part(0, length)
  end
end
