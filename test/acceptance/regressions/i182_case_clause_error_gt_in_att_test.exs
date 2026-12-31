# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Robert Dober
defmodule Test.Acceptance.Regressions.I182CaseClauseErrorGtInAttTest do
  use Support.AcceptanceTestCase

  describe "non regression for correctly closed tags" do
    test "void tag" do
      markdown = "<br a='>'> hello"
      expected = [{"br", [{"a", ">"}], [], %{verbatim: true}}, "hello"]
      assert ast_from_md(markdown) == expected
    end

    test "div tag" do
      markdown = ~s{<div a=">">\nx\n</div>}
      expected = [{"div", [{"a", ">"}], ["x"], %{verbatim: true}}]
      assert ast_from_md(markdown) == expected
    end
  end

  describe "when tag is not closed we shall return an error result (and not crash)" do
    test "void tag" do
      markdown = "<br a='>' hello"
      expected = [{"br", [{"a", ">"}, {"hello", "hello"}], [], %{verbatim: true}}]

      assert as_ast(markdown) ==
               {:error, expected,
                [{:warning, 1, "Missing closing > for br, treated as HTML tag anyway, line may be corrupt"}]}
    end

    test "div tag" do
      markdown = ~s{<div a=">"\nx\n</div>}
      expected = [{"div", [{"a", ">"}], ["x"], %{verbatim: true}}]

      assert as_ast(markdown) ==
               {:error, expected,
                [{:warning, 1, "Missing closing > for div, treated as HTML tag anyway, line may be corrupt"}]}
    end
  end
end
