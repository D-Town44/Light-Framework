defmodule ExampleClient.MixProject do
  use Mix.Project

  def project do
    [
      app: :example_client,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "<%= @elixir_requirement %>",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  # An outbound client depends on nothing in the umbrella: it only knows how to
  # talk to its API.
  defp deps do
    [
      <%= @light_dep %>,
      {:req, "~> 0.5"},
      # Req.Test stubs need Plug.
      {:plug, "~> 1.15", only: :test}
    ]
  end
end
