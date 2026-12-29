defmodule EarmarkHelpersTests.HtmlParserTest do
  use ExUnit.Case, async: true

  import EarmarkParser.Helpers.HtmlParser, only: [parse_html: 1]

  @verbatim %{verbatim: true}

  describe "attributes" do
    [
      {"none", ~s{<div>}, []},
      {"double quoted", ~s{<div a="b c">}, [{"a", "b c"}]},
      {"single quoted", ~s{<div a='b "c"'>}, [{"a", ~s{b "c"}}]},
      {"unquoted", ~s{<div a=b c=d>}, [{"a", "b"}, {"c", "d"}]},
      {"without value", ~s{<div hidden a=b>}, [{"hidden", "hidden"}, {"a", "b"}]},
      {"empty values", ~s{<div a="" b=>}, [{"a", ""}, {"b", ""}]},
      {"spaces around =", ~s{<div a = "b"  c\t=\td>}, [{"a", "b"}, {"c", "d"}]},
      {"not separated", ~s{<div a="b"c='d'>}, [{"a", "b"}, {"c", "d"}]},
      {"> inside quotes", ~s{<div a="b>c">}, [{"a", "b>c"}]},
      {"missing closing quote", ~s{<div a="b c>}, [{"a", ~s{"b}}, {"c", "c"}]},
      {"dashes, digits and underscores", ~s{<div data-a_1="b">}, [{"data-a_1", "b"}]},
      {"parsing stops at unsupported names", ~s{<div a=b :c=d e=f>}, [{"a", "b"}]},
      {"multibyte values", ~s{<div a="日本 語" b=à c='👩‍👩‍👧'>}, [{"a", "日本 語"}, {"b", "à"}, {"c", "👩‍👩‍👧"}]},
      {"multibyte names", ~s{<div é="x" 名前=y ü>}, [{"é", "x"}, {"名前", "y"}, {"ü", "ü"}]}
    ]
    |> Enum.each(fn {name, line, atts} ->
      test name do
        assert parse_html([unquote(line), "</div>"]) == [{"div", unquote(atts), [], @verbatim}]
      end
    end)
  end

  describe "tags" do
    test "self closing" do
      assert parse_html([~s{<my-tag a="b" />}]) == [{"my-tag", [{"a", "b"}], [], @verbatim}]
    end

    test "void tag with suffix" do
      assert parse_html(["<br>suffix"]) == [{"br", [], [], @verbatim}, ["suffix"]]
    end

    test "leading spaces and content" do
      assert parse_html(["  <p >content</p>"]) == [{"p", [], ["content"], @verbatim}]
    end

    test "multibyte tag" do
      assert parse_html(["<ú>content</ú>"]) == [{"ú", [], ["content"], @verbatim}]
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
