# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Robert Dober
defmodule Test.Acceptance.Regressions.I183LongHtmlPrefixRunsTest do
  use Support.AcceptanceTestCase

  describe "too long a prefix" do
    test "still should parse" do
      inner = String.duplicate("--", 50) <> " comment "
      markdown = "<!--" <> inner <> "-->"
      expected = [{:comment, [], [inner], %{comment: true}}]
      assert ast_from_md(markdown) == expected
    end

    test "same for long closing part" do
      inner = " comment " <> String.duplicate("--", 50)
      markdown = "<!--" <> inner <> "-->"
      expected = [{:comment, [], [inner], %{comment: true}}]
      assert ast_from_md(markdown) == expected
    end

    test "still just code" do
      inner = String.duplicate("--", 50) <> " comment"
      markdown = "    <!--" <> inner <> " ->"
      expected = [tag("pre", [tag("code", ["<!--" <> inner <> " ->"])])]
      assert ast_from_md(markdown) == expected
    end
  end

  describe "long prefixes in multiline comments" do
    test "should also parse" do
      opener = String.duplicate("--", 50)
      markdown = ["<!--" <> opener, "hello", "-->"]
      assert ast_from_md(markdown) == [{:comment, [], [opener, "hello", ""], %{comment: true}}]
    end
  end

  describe "shortet prefices" do
    test "as before, I hope" do
      expected = [{:comment, [], [" hello "], %{comment: true}}]
      assert ast_from_md("<!-- hello -->") == expected
    end
  end
end
