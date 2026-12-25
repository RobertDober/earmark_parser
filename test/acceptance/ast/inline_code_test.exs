defmodule Acceptance.Ast.InlineCodeTest do
  use ExUnit.Case, async: true
  import Support.Helpers, only: [as_ast: 1, as_ast: 2, parse_html: 1]
  import EarmarkAstDsl

  describe "Inline Code" do
    test "plain simple" do
      markdown = "`foo`\n"
      html = "<p><code class=\"inline\">foo</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "plain simple, right?" do
      markdown = "`hi`lo`\n"
      html = "<p><code class=\"inline\">hi</code>lo`</p>\n"
      ast = parse_html(html)
      messages = [{:warning, 1, "Closing unclosed backquotes ` at end of input"}]

      assert as_ast(markdown) == {:error, ast, messages}
    end

    test "this time you got it right" do
      markdown = "`a\nb`c\n"
      html = "<p><code class=\"inline\">a b</code>c</p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "and again!!!" do
      markdown = "+ ``a `\n`\n b``c"
      html = "<ul>\n<li><code class=\"inline\">a ` ` b</code>c</li>\n</ul>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end
  end

  describe "Inline Code with escapes" do
    test "a lone escaped backslash" do
      markdown = "`\\\\`"
      html = "<p><code class=\"inline\">\\\\</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "with company" do
      markdown = "`hello \\\\ world`"
      html = "<p><code class=\"inline\">hello \\\\ world</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "unescaped escape" do
      markdown = "`\\`"
      html = "<p><code class=\"inline\">\\</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "backtix cannot be escaped" do
      markdown = "`` \\` ``"
      html = "<p><code class=\"inline\">\\`</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "unless at the beginning" do
      markdown = "\\``code\\`"
      html = "<p>`<code class=\"inline\">code\\</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end
  end

  describe "Inline Code with &" do
    test "html entities are NOT expanded" do
      markdown = "`hello &sect;`"
      {:ok, 
        [{"p", [], [{"code", [{"class", "inline"}], ["hello &amp;sect;"], %{line: 1}}], %{}}],
        []} = as_ast(markdown, expand_entities: true)
    end
  end

  describe "whitespace treatment" do
    test "preserves internal spaces" do
      markdown = "`alpha   beta`"
      html = "<p><code class=\"inline\">alpha   beta</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "preserves one-sided leading space" do
      markdown = "`  alpha beta`"
      html = "<p><code class=\"inline\">  alpha beta</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "removes one space from both ends" do
      markdown = "`  alpha   beta `"
      html = "<p><code class=\"inline\"> alpha   beta</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "converts line endings to spaces" do
      markdown = "`alpha\nbeta`"
      html = "<p><code class=\"inline\">alpha beta</code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "preserves one-sided trailing space" do
      markdown = "`level = `"
      html = "<p><code class=\"inline\">level = </code></p>\n"
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "preserves spaces-only content" do
      markdown = "`  `"

      ast = [
        {"p", [], [{"code", [{"class", "inline"}], ["  "], %{line: 1}}], %{}}
      ]

      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end

    test "inline code inside lists (was regtest #48)" do
      markdown = " * `a\n * b`"
      html = ~s[<ul>\n<li><code class="inline">a * b</code>\n</li>\n</ul>\n]
      ast = parse_html(html)
      messages = []

      assert as_ast(markdown) == {:ok, ast, messages}
    end
  end

  describe "closing and reopening" do
    test "two codes" do
      markdown = """
      ` Single Opens
      ` Single Closes ``Double reopens
      """

      ast = [
        p([tag("code", "Single Opens", [class: "inline"], %{line: 1}), " Single Closes ``Double reopens"])
      ]

      messages = [{:warning, 2, "Closing unclosed backquotes `` at end of input"}]

      assert as_ast(markdown) == {:error, ast, messages}
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
