defmodule LightInstaller.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/D-Town44/Light-Framework"

  # The installer ships as a Mix archive, so it must not depend on anything
  # outside Elixir itself: archives cannot carry dependencies.
  def project do
    [
      app: :light_installer,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      deps: [],
      aliases: aliases(),
      description: "Generates a new Light Framework umbrella with `mix light.install`.",
      package: package(),
      source_url: @source_url,
      elixirc_options: [warnings_as_errors: true]
    ]
  end

  def application do
    [extra_applications: [:eex, :mix]]
  end

  def cli do
    [preferred_envs: [precommit: :test]]
  end

  defp aliases do
    [
      precommit: ["compile --warnings-as-errors", "format --check-formatted", "test"]
    ]
  end

  defp package do
    [
      licenses: ["MIT"],
      links: %{"GitHub" => @source_url},
      files: ~w(lib templates mix.exs README.md)
    ]
  end
end
