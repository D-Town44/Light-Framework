defmodule Workflows do
  @moduledoc """
  Business-logic orchestration.

  A workflow reads like a checklist: load what is needed (queries), do each
  step (activities, outbound clients), return the result. It does not get into
  low-level detail and has no private functions: logic that wants a private
  function belongs in a new activity. `use Light.Workflow` warns when one
  appears.

  Name a workflow for what it does, verb first (`RegisterUser`, `CancelOrder`),
  one module per file in `lib/workflows/`, entered through `run/1`.
  """
end
