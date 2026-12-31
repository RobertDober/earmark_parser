defmodule EarmarkParser.Ast.Renderer.HtmlRenderer do
  import EarmarkParser.Context, only: [prepend: 2]
  import EarmarkParser.Helpers.HtmlParser
  import EarmarkParser.Helpers.AstHelpers, only: [annotate: 2]
  import EarmarkParser.Message, only: [add_message: 2]

  @moduledoc false

  # Structural Renderer for html blocks
  def render_html_block(lines, context, annotation)

  def render_html_block(lines, context, annotation) do
    {[tag], error} = parse_html(lines)

    tag_ =
      if annotation do
        annotate(tag, annotation)
      else
        tag
      end

    if error do
      options1 =
        add_message(
          context.options,
          {:warning, context.options.line, error}
        )

      %{context | options: options1} |> prepend(tag_)
    else
      prepend(context, tag_)
    end
  end

  def render_html_oneline([line | _], context, annotation \\ []) do
    {[tag | rest], error} = parse_html([line])

    tag_ =
      if annotation do
        annotate(tag, annotation)
      else
        tag
      end

    if error do
      options1 =
        add_message(
          context.options,
          {:warning, context.options.line, error}
        )

      %{context | options: options1} |> prepend([tag_ | rest])
    else
      prepend(context, [tag_ | rest])
    end
  end

  def render_html_comment_line(line) do
    html_comment_start = ~r{\A\s*<!--}u
    html_comment_end = ~r{-->.*\z}u

    line
    |> String.replace(html_comment_start, "")
    |> String.replace(html_comment_end, "")
  end
end
