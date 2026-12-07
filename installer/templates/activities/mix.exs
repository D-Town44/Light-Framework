defmodule Activities.MixProject do
  use Mix.Project

  def project do
    [
      app: :activities,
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

  # Activities write through SharedDB. They do not call workflows, queries or
  # each other: composing steps is a workflow's job.
  defp deps do
    [
      <%= @light_dep %>,
      {:shared_db, in_umbrella: true}
    ]
  end

  defp aliases do
    [<%= if @db do %>
      test: ["ecto.create --quiet -r SharedDB.Repo", "ecto.migrate --quiet -r SharedDB.Repo", "test"]
    <% end %>]
  end
end
