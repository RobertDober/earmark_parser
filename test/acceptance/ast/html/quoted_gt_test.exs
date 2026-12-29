defmodule Acceptance.Ast.Html.QuotedGtTest do
  use ExUnit.Case, async: true
  import Support.Helpers, only: [as_ast: 1]

  @verbatim %{verbatim: true}

  describe "> inside a quoted attribute" do
    test "does not end the tag" do
      markdown = ~s{<div title="a > b" class="x">\ntext\n</div>}
      ast = [{"div", [{"title", "a > b"}, {"class", "x"}], ["text"], @verbatim}]

      assert as_ast(markdown) == {:ok, ast, []}
    end

    for {name, line} <- [
          {"open tag", ~s{<div title="a > b"}},
          {"single quotes", ~s{<div title='a > b'}},
          {"void tag", ~s{<img alt="a > b"}},
          {"self closing tag", ~s{<x-y a="/>"}},
          {"one line tag", ~s{<p a="></p>"}}
        ] do
      test "an unfinished #{name} is text" do
        assert as_ast(unquote(line)) == {:ok, [{"p", [], [unquote(line)], %{}}], []}
      end
    end

    test "tag continued on the next line is text, as without the >" do
      markdown = ~s{<div title="a > b"\n  class="x">\ntext}
      ast = [{"p", [], [~s{<div title="a > b"\n  class="x">\ntext}], %{}}]

      assert as_ast(markdown) == {:ok, ast, []}
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
