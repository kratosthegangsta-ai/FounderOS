defmodule OptimalEngine.Memory.LearningTest do
  use ExUnit.Case, async: false

  alias OptimalEngine.Memory.Learning

  test "classifies error messages using the cached taxonomy" do
    Learning.error("test-tool", "Permission denied while opening the file", "test context")

    # A system message is ordered after the cast, so the GenServer has applied
    # the error before its state is inspected.
    state = :sys.get_state(Learning)
    [episode | _] = state.episodes

    assert episode.error_type == "permission_denied"
    assert episode.tool_name == "test-tool"
  end

  test "unknown errors retain the fallback classification" do
    Learning.error("test-tool", "an unclassified diagnostic", "test context")

    state = :sys.get_state(Learning)
    [episode | _] = state.episodes

    assert episode.error_type == "unknown_error"
  end
end
