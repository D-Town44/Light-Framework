%{
  configs: [
    %{
      name: "default",
      files: %{
        included: ["apps/*/lib/", "apps/*/test/", "config/"],
        excluded: [~r"/_build/", ~r"/deps/"]
      },
      strict: true,
      checks: %{
        disabled: [
          # Workflows end their `with` chain on the last step's result
          # (`{:ok, user} <- CreateUser.run(params) do {:ok, user}`) so they read
          # as a checklist and gain steps without reshaping.
          {Credo.Check.Refactor.RedundantWithClauseResult, []}
        ]
      }
    }
  ]
}
