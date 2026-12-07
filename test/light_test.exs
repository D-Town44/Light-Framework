defmodule LightTest do
  use ExUnit.Case, async: true

  doctest Light

  defmodule SampleActivity do
    use Light.Activity
  end

  defmodule SampleQuery do
    use Light.Query
  end

  defmodule SampleClient do
    use Light.Client
  end

  test "each layer module tags the modules that use it" do
    assert Light.layer(SampleActivity) == :activity
    assert Light.layer(SampleQuery) == :query
    assert Light.layer(SampleClient) == :client
  end

  test "layer/1 is nil for modules outside Light and for unknown modules" do
    assert Light.layer(Enum) == nil
    assert Light.layer(This.Module.Does.Not.Exist) == nil
  end

  test "layers/0 lists every layer" do
    assert Light.layers() == [:workflow, :activity, :query, :client]
  end
end
