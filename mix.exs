defmodule Light.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/D-Town44/Light-Framework"

  def project do
    [
      app: :light,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      aliases: aliases(),
      description: description(),
      package: package(),
      docs: docs(),
      name: "Light",
      source_url: @source_url
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  def cli do
    [preferred_envs: [precommit: :test]]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.34", only: :dev, runtime: false}
    ]
  end

  defp aliases do
    [
      precommit: ["compile --warnings-as-errors", "format --check-formatted", "test"]
    ]
  end

  defp description do
    "Organises an Elixir umbrella into inbound APIs, workflows, activities, queries " <>
      "and outbound clients, so a backend stays scalable, maintainable and extendable."
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib mix.exs README.md LICENSE CHANGELOG.md)
    ]
  end

  defp docs do
    [
      main: "readme",
      source_ref: "v#{@version}",
      extras: ["README.md", "CHANGELOG.md"],
      groups_for_modules: [
        Layers: [Light.Workflow, Light.Activity, Light.Query, Light.Client]
      ]
    ]
  end
end
