defmodule Light.WorkflowTest do
  use ExUnit.Case, async: true

  import ExUnit.CaptureIO

  # Each test compiles its own uniquely named module, so they can run async.
  defp compile(source) do
    capture_io(:stderr, fn -> Code.compile_string(source, "workflow_test_source.ex") end)
  end

  defp unique_module, do: "Light.WorkflowTest.Mod#{System.unique_integer([:positive])}"

  test "a workflow with only public functions compiles without warnings" do
    module = unique_module()

    warnings =
      compile("""
      defmodule #{module} do
        use Light.Workflow

        def run(x), do: {:ok, x}
      end
      """)

    assert warnings == ""
    assert Light.layer(Module.concat([module])) == :workflow
  end

  test "warns about every private function and macro, at its own line" do
    module = unique_module()

    warnings =
      compile("""
      defmodule #{module} do
        use Light.Workflow

        def run(x), do: helper(x) + other(x, x)

        defp helper(x), do: x

        defp other(x, y), do: x + y

        defmacrop noop(x), do: x
      end
      """)

    assert warnings =~ "defines private function helper/1"
    assert warnings =~ "defines private function other/2"
    assert warnings =~ "defines private function noop/1"
    assert warnings =~ "workflow_test_source.ex:6"
    assert warnings =~ "workflow_test_source.ex:8"
    assert warnings =~ "Workflows should not have private functions"
  end

  test "allow_private: true opts out of the check" do
    warnings =
      compile("""
      defmodule #{unique_module()} do
        use Light.Workflow, allow_private: true

        def run(x), do: helper(x)

        defp helper(x), do: x
      end
      """)

    refute warnings =~ "private function"
  end

  test "allow_private must be a boolean" do
    assert_raise ArgumentError, ~r/:allow_private to be a boolean/, fn ->
      compile("""
      defmodule #{unique_module()} do
        use Light.Workflow, allow_private: :yes
      end
      """)
    end
  end
end
