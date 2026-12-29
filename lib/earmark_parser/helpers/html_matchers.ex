defmodule EarmarkParser.Helpers.HtmlMatchers do
  @moduledoc false

  # Recognizes HTML constructs at the beginning of a line by means of pattern matching.
  # All functions working on tags return the name of the tag or `nil`.

  @void_tags ~w{area base br col embed hr img input link meta param source track wbr}

  defguard is_space(char) when char in [?\s, ?\t, ?\n, ?\v, ?\f, ?\r]

  # Tag names are ASCII only, therefore text like `<名前>` is not mistaken for a tag
  defguard is_tag_char(char)
           when char in ?a..?z or char in ?A..?Z or char in ?0..?9 or char in [?-, ?_]

  @doc "`<br>`, `<img src='...'>`, etc, anything may follow"
  def void_tag("<" <> rest) do
    tag = _void_prefix(rest)

    if tag && String.contains?(rest, ">") do
      tag
    end
  end

  def void_tag(_) do
    nil
  end

  # N.B. That only the prefix is checked, thus `colgroup` is treated like `col`
  def void_tag?(tag) do
    _void_prefix(tag) != nil
  end

  @doc "`<tag ...>...</tag>`, anything may follow"
  def one_line_tag(line) do
    with {tag, <<char, _::binary>> = rest} when char != ?/ <- _open_tag(line),
         [_, content] <- :binary.split(rest, ">"),
         true <- String.contains?(content, "</#{tag}>") do
      tag
    else
      _ -> nil
    end
  end

  @doc "`<tag ... />`, anything may follow"
  def self_closing_tag(line) do
    case _open_tag(line) do
      {tag, "/>" <> _} ->
        tag

      {tag, <<char, rest::binary>>} when is_space(char) ->
        if String.contains?(rest, "/>") do
          tag
        end

      _ ->
        nil
    end
  end

  @doc "`<tag ...>`, anything may follow"
  def open_tag(line) do
    case _open_tag(line) do
      {tag, ">" <> _} ->
        tag

      {tag, <<char, rest::binary>>} when is_space(char) ->
        if String.contains?(rest, ">") do
          tag
        end

      _ ->
        nil
    end
  end

  @doc "`</tag>`, anything may follow"
  def close_tag("</" <> rest) do
    case _split_tag(rest) do
      {tag, ">" <> _} -> tag
      _ -> nil
    end
  end

  def close_tag(_) do
    nil
  end

  @doc "A comment that is closed at the very end of the line"
  def complete_comment?("<!--" <> rest) do
    _ends_comment?(rest)
  end

  def complete_comment?(_) do
    false
  end

  def comment_start?(line) do
    String.starts_with?(line, "<!--")
  end

  def skip_spaces(<<char, rest::binary>>) when is_space(char) do
    skip_spaces(rest)
  end

  def skip_spaces(string) do
    string
  end

  def trim_trailing_spaces("") do
    ""
  end

  def trim_trailing_spaces(string) do
    size = byte_size(string) - 1

    case string do
      <<prefix::binary-size(size), char>> when is_space(char) -> trim_trailing_spaces(prefix)
      _ -> string
    end
  end

  # Whitespace is allowed between the closing `--` and `>`
  defp _ends_comment?(<<"--", rest::binary>>) do
    skip_spaces(rest) == ">" || _ends_comment?(<<"-", rest::binary>>)
  end

  defp _ends_comment?(<<_, rest::binary>>) do
    _ends_comment?(rest)
  end

  defp _ends_comment?("") do
    false
  end

  # Assures that the name of the tag is complete
  defp _open_tag("<" <> rest) do
    case _split_tag(rest) do
      {_, <<char, _::binary>>} = result when is_space(char) or char in [?>, ?/] -> result
      _ -> nil
    end
  end

  defp _open_tag(_) do
    nil
  end

  defp _split_tag(string) do
    case _tag_size(string, 0) do
      0 ->
        nil

      size ->
        <<tag::binary-size(size), rest::binary>> = string
        {tag, rest}
    end
  end

  defp _tag_size(<<char, rest::binary>>, size) when is_tag_char(char) do
    _tag_size(rest, size + 1)
  end

  defp _tag_size(_, size) do
    size
  end

  for tag <- @void_tags do
    defp _void_prefix(unquote(tag) <> _) do
      unquote(tag)
    end
  end

  defp _void_prefix(_) do
    nil
  end
end

# SPDX-License-Identifier: Apache-2.0
