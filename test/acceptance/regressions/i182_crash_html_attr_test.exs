# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Robert Dober
defmodule Test.Acceptance.Regressions.HtmlAttributeWithGtTest do
  use ExUnit.Case, async: true
  import EarmarkParser, only: [as_ast: 1]

  @verbatim %{verbatim: true}

  describe "the only > is inside an attribute value" do
    test "open tag" do
      assert as_ast(~s(<div a=">")) ==
               {:error, [{"div", [{"a", ">"}], [], @verbatim}], [{:warning, 1, "Failed to find closing <div>"}]}
    end

    test "open tag with content" do
      assert as_ast(~s(<div a=">"\nx\n</div>)) == {:ok, [{"div", [{"a", ">"}], ["x"], @verbatim}], []}
    end

    test "void tag" do
      assert as_ast(~s(<br a=">")) == {:ok, [{"br", [{"a", ">"}], [], @verbatim}], []}
    end

    test "text that is not an attribute is kept" do
      assert {:error, [{"div", [{"a", ">"}], ["&x"], @verbatim}], _} = as_ast(~s(<div a=">" &x))
    end
  end

  test "a > inside an attribute value of a complete tag" do
    assert as_ast(~s(<div a=">">x</div>)) == {:ok, [{"div", [{"a", ">"}], ["x"], @verbatim}], []}
  end
end
