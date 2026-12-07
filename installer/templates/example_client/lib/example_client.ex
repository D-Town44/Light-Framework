defmodule ExampleClient do
  @moduledoc """
  An example outbound client: it talks to one external HTTP API and nothing
  else.

  A client takes parameters and translates them into calls to its API. It
  holds no logic specific to this business, so it could be lifted into another
  project unchanged. Deciding *when* to make a call is a workflow's job.

  Configure the API's address with `config :example_client, base_url: ...`
  (`EXAMPLE_CLIENT_BASE_URL` in production). In tests, requests go to
  `Req.Test` stubs (see `config/test.exs`).
  """

  use Light.Client

  @doc """
  Fetches the API's status.
  """
  @spec get_status() :: {:ok, map()} | {:error, term()}
  def get_status do
    case Req.get(new(), url: "/status") do
      {:ok, %Req.Response{status: 200, body: body}} -> {:ok, body}
      {:ok, %Req.Response{status: status}} -> {:error, {:unexpected_status, status}}
      {:error, exception} -> {:error, exception}
    end
  end

  defp new do
    Req.new(base_url: Application.fetch_env!(:example_client, :base_url), retry: false)
    |> Req.merge(Application.get_env(:example_client, :req_options, []))
  end
end
