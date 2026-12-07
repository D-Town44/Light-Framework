defmodule <%= @api_module %>.MixProject do
  use Mix.Project

  def project do
    [
      app: :<%= @api_app %>,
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
    [
      mod: {<%= @api_module %>.Application, []},
      extra_applications: [:logger]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # The inbound API calls workflows (for anything that changes state) and
  # queries (for reads). It never calls activities or SharedDB directly.
  defp deps do
    [
      {:workflows, in_umbrella: true},
      {:queries, in_umbrella: true}<%= if @phx do %>,
      {:phoenix, "~> 1.8"},
      {:bandit, "~> 1.5"},
      {:jason, "~> 1.4"}<% end %>
    ]
  end

  defp aliases do
    [<%= if @db do %>
      test: ["ecto.create --quiet -r SharedDB.Repo", "ecto.migrate --quiet -r SharedDB.Repo", "test"]
    <% end %>]
  end
end
