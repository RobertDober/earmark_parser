# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Robert Dober
defmodule Test.Acceptance.Regressions.HtmlCommentDashesTest do
  use ExUnit.Case, async: true
  import EarmarkParser, only: [as_ast: 1]

  describe "many dashes in a comment do not reach the match limit" do
    test "text after the comment" do
      assert {:ok, [{:comment, [], [_], %{comment: true}}], []} =
               as_ast("<!--" <> String.duplicate("-", 10_000) <> "> x")
    end

    test "many comments on a line, the last one is not closed" do
      assert {:ok, [{:comment, [], [""], %{comment: true}}], []} =
               as_ast(String.duplicate("<!---->", 1000) <> "<!--")
    end

    test "comment that is not closed" do
      dashes = String.duplicate("-", 10_000)
      assert {:ok, [{:comment, [], [^dashes], %{comment: true}}], []} = as_ast("<!--" <> dashes)
    end
  end
end
