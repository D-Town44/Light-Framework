defmodule Light.Client do
  @moduledoc """
  An outbound client talks to one external API or third party: an email
  provider, an SMS gateway, a data vendor.

  Each client is its own umbrella app (`apps/<name>_client`). A client takes
  parameters and translates them into calls to its API; it holds no logic
  specific to your business, so it could be lifted into another project
  unchanged. Deciding *when* to send an email, and to whom, is a workflow's job;
  the client only knows *how*.

      defmodule EmailClient do
        use Light.Client

        def send_email(to, subject, body) do
          Req.post(base_url() <> "/emails", json: %{to: to, subject: subject, body: body})
        end

        defp base_url, do: Application.fetch_env!(:email_client, :base_url)
      end
  """

  defmacro __using__(_opts) do
    Light.__layer_quote__(:client)
  end
end
