defmodule Light do
  @moduledoc """
  Light Framework organises an Elixir backend into a small number of layers,
  each with one job, wired together as apps in an umbrella:

  | Layer | App | Job |
  |-------|-----|-----|
  | Inbound API | `<app>_api` | Accept a request, authenticate it, hand its parameters to a workflow (or a query, for reads) |
  | Workflow | `workflows` | Orchestrate business logic; reads like a checklist |
  | Activity | `activities` | The smallest unit of business logic: write a row, transform data |
  | Query | `queries` | Read from a data store |
  | SharedDB | `shared_db` | Repo, schemas and migrations |
  | Outbound client | `<name>_client` | Translate parameters into calls to one external API |

  Dependencies point one way only:

      API -> Workflows -> Activities -> SharedDB
      API -> Queries -> SharedDB
      Workflows -> Queries
      Workflows -> Clients

  Because each layer is its own umbrella app, the compiler enforces this:
  calling a module from an app you do not depend on is a compile warning.

  Modules opt into their layer with `use`:

    * `use Light.Workflow`
    * `use Light.Activity`
    * `use Light.Query`
    * `use Light.Client`

  A new project is generated with `mix light.install` (from the `light_installer`
  archive), which also writes `LightDocs.md`: the conventions in full, for
  people and AI agents.
  """

  @layers [:workflow, :activity, :query, :client]

  @typedoc "A Light layer a module can belong to."
  @type layer :: :workflow | :activity | :query | :client

  @doc """
  The layers a module can declare with `use`.
  """
  @spec layers() :: [layer()]
  def layers, do: @layers

  @doc """
  Returns the layer `module` declared with `use Light.<Layer>`, or `nil` when it
  declared none (or is not loaded).

      iex> Light.layer(String)
      nil
  """
  @spec layer(module()) :: layer() | nil
  def layer(module) when is_atom(module) do
    if Code.ensure_loaded?(module) and function_exported?(module, :__light__, 1) do
      module.__light__(:layer)
    end
  end

  @doc false
  # Shared by the `__using__` of every layer module.
  def __layer_quote__(layer) when layer in @layers do
    quote do
      @doc false
      def __light__(:layer), do: unquote(layer)
    end
  end
end
