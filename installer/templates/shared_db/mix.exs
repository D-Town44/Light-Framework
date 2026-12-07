defmodule SharedDB.MixProject do
  use Mix.Project

  def project do
    [
      app: :shared_db,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "<%= @elixir_requirement %>",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps()
    ]
  end

  def application do
    [<%= if @db do %>
      mod: {SharedDB.Application, []},<% end %>
      extra_applications: [:logger]
    ]
  end

  # test/support holds SharedDB.DataCase. Apps that depend on shared_db are
  # compiled in the same environment, so their tests can use it too.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [<%= if @db do %>
      {:ecto_sql, "~> 3.13"},
      {:postgrex, ">= 0.0.0"},
      {:jason, "~> 1.4"}
    <% end %>]
  end

  defp aliases do
    [<%= if @db do %>
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate --quiet", "test"]
    <% end %>]
  end
end
