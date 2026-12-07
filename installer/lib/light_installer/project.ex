defmodule LightInstaller.Project do
  @moduledoc """
  Everything the generator needs to know about the project being created:
  names, paths and which optional pieces to include.
  """

  @light_requirement "~> 0.1"
  @light_git_url "https://github.com/D-Town44/Light-Framework.git"

  # Names the generator uses for its own apps; a project cannot share one, or
  # its umbrella would contain two apps with the same name.
  @reserved ~w(workflows activities queries shared_db example_client light light_installer)

  @type t :: %__MODULE__{
          path: Path.t(),
          app: String.t(),
          app_module: String.t(),
          api_app: String.t(),
          api_module: String.t(),
          phx: boolean(),
          db: boolean(),
          examples: boolean(),
          example_client: boolean(),
          agent_files: boolean(),
          light_dep: String.t()
        }

  @enforce_keys [:path, :app, :app_module, :api_app, :api_module, :light_dep]
  defstruct [
    :path,
    :app,
    :app_module,
    :api_app,
    :api_module,
    :light_dep,
    phx: true,
    db: true,
    examples: true,
    example_client: true,
    agent_files: true
  ]

  @doc """
  Builds a project from the target path and the parsed command-line options.

  Returns `{:error, message}` when the app or module name is unusable.
  """
  @spec new(Path.t(), keyword()) :: {:ok, t()} | {:error, String.t()}
  def new(path, opts) do
    path = Path.expand(path)
    app = opts[:app] || Path.basename(path)
    app_module = opts[:module] || Macro.camelize(app)

    with :ok <- validate_app(app),
         :ok <- validate_module(app_module) do
      {:ok,
       %__MODULE__{
         path: path,
         app: app,
         app_module: app_module,
         api_app: "#{app}_api",
         api_module: "#{app_module}API",
         phx: Keyword.get(opts, :phx, true),
         db: Keyword.get(opts, :db, true),
         examples: Keyword.get(opts, :examples, true),
         example_client: Keyword.get(opts, :example_client, true),
         agent_files: Keyword.get(opts, :agent_files, true),
         light_dep: light_dep(opts)
       }}
    end
  end

  defp validate_app(app) do
    cond do
      not Regex.match?(~r/^[a-z][a-z0-9_]*$/, app) ->
        {:error,
         "Application name must start with a lowercase letter and contain only " <>
           "lowercase letters, numbers and underscores, got: #{inspect(app)}. " <>
           "Pass --app to choose a different name."}

      app in @reserved ->
        {:error,
         "Application name #{inspect(app)} is used by one of the generated apps. " <>
           "Pass --app to choose a different name."}

      true ->
        :ok
    end
  end

  defp validate_module(module) do
    if Regex.match?(~r/^[A-Z]\w*(\.[A-Z]\w*)*$/, module) do
      :ok
    else
      {:error,
       "Module name must be a valid Elixir alias (for example MyApp), got: #{inspect(module)}"}
    end
  end

  # How each generated app depends on :light. Hex is the default; --light-path
  # points at a local checkout (for developing Light itself) and --light-git at
  # the GitHub repository (before a Hex release exists).
  defp light_dep(opts) do
    cond do
      path = opts[:light_path] -> ~s({:light, path: #{inspect(Path.expand(path))}})
      opts[:light_git] -> ~s({:light, git: #{inspect(@light_git_url)}, branch: "main"})
      true -> ~s({:light, #{inspect(@light_requirement)}})
    end
  end
end
