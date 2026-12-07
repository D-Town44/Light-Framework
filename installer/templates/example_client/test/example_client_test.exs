defmodule ExampleClientTest do
  use ExUnit.Case, async: true

  test "get_status/0 returns the decoded body" do
    Req.Test.stub(ExampleClient, fn conn ->
      assert conn.request_path == "/status"
      Req.Test.json(conn, %{"status" => "ok"})
    end)

    assert ExampleClient.get_status() == {:ok, %{"status" => "ok"}}
  end

  test "get_status/0 reports an unexpected status" do
    Req.Test.stub(ExampleClient, &Plug.Conn.send_resp(&1, 503, ""))

    assert ExampleClient.get_status() == {:error, {:unexpected_status, 503}}
  end
end
