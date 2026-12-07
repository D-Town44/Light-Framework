defmodule Light.Workflow do
  @moduledoc """
  A workflow orchestrates business logic. It does not get into low-level
  details: it should read like a checklist of high-level steps, each of which is
  an activity, a query or an outbound client call.

      defmodule Workflows.CancelOrder do
        use Light.Workflow

        alias Activities.Orders.MarkCancelled
        alias Activities.Payments.RefundPayment
        alias Queries.Orders.GetOrder

        def run(order_id) do
          with {:ok, order} <- GetOrder.run(order_id),
               {:ok, order} <- MarkCancelled.run(order),
               {:ok, _refund} <- RefundPayment.run(order) do
            {:ok, order}
          end
        end
      end

  ## No private functions

  A private function in a workflow is a code smell: it is low-level logic that
  belongs in a new activity (or query) where it can be named, reused and tested
  on its own. `use Light.Workflow` emits a compile-time warning for every
  `defp` and `defmacrop` in the module. Compile with `--warnings-as-errors` to
  make that a hard rule.

  When a private function is genuinely warranted, opt out for that module and
  say why:

      # Pattern-matching helper on a webhook payload; not business logic.
      use Light.Workflow, allow_private: true
  """

  defmacro __using__(opts) do
    allow_private = Keyword.get(opts, :allow_private, false)

    unless is_boolean(allow_private) do
      raise ArgumentError,
            "use Light.Workflow expects :allow_private to be a boolean, got: #{inspect(allow_private)}"
    end

    quote do
      @light_allow_private unquote(allow_private)
      @before_compile Light.Workflow
      unquote(Light.__layer_quote__(:workflow))
    end
  end

  @doc false
  defmacro __before_compile__(env) do
    unless Module.get_attribute(env.module, :light_allow_private) do
      for {name, arity} = definition <- private_definitions(env.module) do
        IO.warn(
          "#{inspect(env.module)} defines private function #{name}/#{arity}. " <>
            "Workflows should not have private functions: move this logic into an " <>
            "activity (or a query) and call it from the workflow, or opt out with " <>
            "`use Light.Workflow, allow_private: true`.",
          %{env | line: definition_line(env, definition), function: nil}
        )
      end
    end

    :ok
  end

  defp private_definitions(module) do
    (Module.definitions_in(module, :defp) ++ Module.definitions_in(module, :defmacrop))
    |> Enum.sort()
  end

  defp definition_line(env, definition) do
    case Module.get_definition(env.module, definition) do
      {:v1, _kind, meta, _clauses} -> Keyword.get(meta, :line, env.line)
      nil -> env.line
    end
  end
end
