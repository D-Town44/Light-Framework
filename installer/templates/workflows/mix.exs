defmodule Workflows.MixProject do
  use Mix.Project

  def project do
    [
      app: :workflows,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "<%= @elixir_requirement %>",
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  # Workflows orchestrate activities, queries and outbound clients. They never
  # call the inbound API.
  defp deps do
    [
      <%= @light_dep %>,
      {:activities, in_umbrella: true},
      {:queries, in_umbrella: true}<%= if @example_client do %>,
      {:example_client, in_umbrella: true}<% end %><%= if @db do %>,
      # Only for SharedDB.DataCase in tests.
      {:shared_db, in_umbrella: true, only: :test}<% end %>
    ]
  end

  defp aliases do
    [<%= if @db do %>
      test: ["ecto.create --quiet -r SharedDB.Repo", "ecto.migrate --quiet -r SharedDB.Repo", "test"]
    <% end %>]
  end
end
