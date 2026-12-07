defmodule <%= @app_module %>.Umbrella.MixProject do
  use Mix.Project

  def project do
    [
      apps_path: "apps",
      version: "0.1.0",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      releases: [
        <%= @app %>: [
          applications: [
            <%= @api_app %>: :permanent,
            workflows: :permanent,
            activities: :permanent,
            queries: :permanent,
            shared_db: :permanent<%= if @example_client do %>,
            example_client: :permanent<% end %>
          ]
        ]
      ]
    ]
  end

  def cli do
    [preferred_envs: [precommit: :test]]
  end

  # Dependencies listed here are available only to this umbrella project and
  # cannot be used by the applications inside apps/.
  defp deps do
    [
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false}
    ]
  end

  defp aliases do
    [
      setup: ["deps.get"<%= if @db do %>, "ecto.setup"<% end %>],<%= if @db do %>
      "ecto.setup": ["ecto.create", "ecto.migrate", "run apps/shared_db/priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      # `mix test` from the root starts every app, SharedDB.Repo included,
      # before any app's tests run, so the test database must exist first.
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"],<% end %>
      # Run before every push: the same steps CI runs, on the whole suite.
      precommit: [
        "compile --warnings-as-errors",
        "deps.unlock --unused",
        "format",
        "credo --strict",
        "test"
      ]
    ]
  end
end
