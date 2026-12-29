defmodule EarmarkHelpersTests.HtmlMatchersTest do
  use ExUnit.Case, async: true

  import EarmarkParser.Helpers.HtmlMatchers

  [
    # {function, line, expected}
    {:void_tag, "<br>", "br"},
    {:void_tag, "<img src='a'/> text", "img"},
    {:void_tag, "<br", nil},
    {:void_tag, "<div>", nil},
    {:void_tag, " <br>", nil},
    {:void_tag, "<br/>", "br"},
    {:void_tag, "<col span='2'>", "col"},
    {:void_tag, "<colgroup>", nil},
    {:void_tag, "<br-x>", nil},
    {:void_tag?, "col", true},
    {:void_tag?, "colgroup", false},
    {:open_tag, "<colgroup>", "colgroup"},
    {:one_line_tag, "<p>a</p>", "p"},
    {:one_line_tag, "<my-tag a='b'>a</my-tag> suffix", "my-tag"},
    {:one_line_tag, "<p>a</div>", nil},
    {:one_line_tag, "<p </p>", nil},
    {:one_line_tag, "<p/></p>", nil},
    {:self_closing_tag, "<a/>", "a"},
    {:self_closing_tag, "<a b='c' /> suffix", "a"},
    {:self_closing_tag, "<a>", nil},
    {:open_tag, "<div>", "div"},
    {:open_tag, "<div class='a'>text", "div"},
    {:open_tag, "<div", nil},
    {:open_tag, "<div class='a'", nil},
    {:open_tag, "<http://example.com>", nil},
    {:open_tag, "<>", nil},
    {:open_tag, "<名前>", nil},
    {:open_tag, "<ú>", nil},
    {:open_tag, "<div 名前='x'>", "div"},
    {:close_tag, "</div> suffix", "div"},
    {:close_tag, "</div >", nil},
    {:close_tag, "</>", nil},
    {:close_tag, "<div>", nil},
    {:complete_comment?, "<!-- a -->", true},
    {:complete_comment?, "<!---->", true},
    {:complete_comment?, "<!-- a -- >", false},
    {:complete_comment?, "<!-- a -- b --->", true},
    {:complete_comment?, "<!--->", false},
    {:complete_comment?, "<!-- a --> b", false},
    {:complete_comment?, "<!-- a", false},
    {:comment_start?, "<!-- a", true},
    {:comment_start?, "<!- a", false}
  ]
  |> Enum.each(fn {function, line, expected} ->
    test "#{function} #{line}" do
      assert unquote(function)(unquote(line)) == unquote(expected)
    end
  end)
end

# SPDX-License-Identifier: Apache-2.0
