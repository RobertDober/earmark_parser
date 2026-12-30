defmodule EarmarkParser.Ast.Renderer.HtmlRenderer do
  import EarmarkParser.Context, only: [prepend: 2]
  import EarmarkParser.Helpers.HtmlMatchers, only: [skip_spaces: 1]
  import EarmarkParser.Helpers.HtmlParser
  import EarmarkParser.Helpers.AstHelpers, only: [annotate: 2]

  @moduledoc false

  # Structural Renderer for html blocks
  def render_html_block(lines, context, annotation)

  def render_html_block(lines, context, annotation) do
    [tag] = parse_html(lines)

    tag_ =
      if annotation do
        annotate(tag, annotation)
      else
        tag
      end

    prepend(context, tag_)
  end

  def render_html_oneline([line | _], context, annotation \\ []) do
    [tag | rest] = parse_html([line])

    tag_ =
      if annotation do
        annotate(tag, annotation)
      else
        tag
      end

    prepend(context, [tag_ | rest])
  end

  def render_html_comment_line(line) do
    line
    |> _remove_comment_start()
    |> String.split("-->", parts: 2)
    |> hd()
  end

  defp _remove_comment_start(line) do
    case skip_spaces(line) do
      "<!--" <> rest -> rest
      _ -> line
    end
  end
end
