defmodule EarmarkParser.Helpers.HtmlParser do
  @moduledoc false

  import EarmarkParser.Helpers.HtmlMatchers

  def parse_html(lines)

  def parse_html([tag_line | rest]) do
    case _parse_tag(tag_line) do
      {:ok, tag, ""} -> [_parse_rest(rest, tag, [])]
      {:ok, tag, suffix} -> [_parse_rest(rest, tag, [suffix])]
      {:ext, tag, ""} -> [_parse_rest(rest, tag, [])]
      {:ext, tag, suffix} -> [_parse_rest(rest, tag, []), [suffix]]
    end
  end

  @doc """
  Checks that the opening tag ends on this line, a `>` inside a quoted attribute value does not
  end the tag. `parse_html` can only parse lines for which this is true.
  """
  def complete_tag?(line) do
    case _parse_tag_head(line) do
      {_tag, _atts, rest} -> String.contains?(rest, ">")
      nil -> false
    end
  end

  # Parse One Tag
  # -------------

  # Any non ASCII character is allowed in names, matching with `utf8` assures that we never
  # split a multibyte character
  defguardp is_name_char(char)
            when is_tag_char(char) or char > 127

  defp _parse_tag(string) do
    {tag, atts, rest} = _parse_tag_head(string)
    _parse_tag_tail(rest, tag, atts)
  end

  # Parses up to, but not including, the end of the tag
  # Are leading and trailing "-"s ok?
  defp _parse_tag_head(string) do
    with "<" <> rest <- skip_spaces(string),
         {tag, rest1} when tag != "" <- _parse_name(rest) do
      {atts, rest2} = _parse_atts(skip_spaces(rest1), [])
      {tag, atts, rest2}
    else
      _ -> nil
    end
  end

  defp _parse_atts(string, atts) do
    case _parse_name(string) do
      {"", _} ->
        {atts, string}

      {name, rest} ->
        {value, rest1} = _parse_att_value(skip_spaces(rest), name)
        _parse_atts(skip_spaces(rest1), [{name, value} | atts])
    end
  end

  # An attribute without a value, e.g. `disabled`, has its name as value
  defp _parse_att_value(<<?=, rest::binary>>, _name) do
    rest |> skip_spaces() |> _parse_value()
  end

  defp _parse_att_value(rest, name) do
    {name, rest}
  end

  # If the closing quote is missing, the opening quote is just a part of an unquoted value
  defp _parse_value(<<quote_char, rest::binary>> = string) when quote_char in [?", ?'] do
    case _quoted_size(rest, quote_char, 0) do
      nil ->
        _split(string, _unquoted_size(string, 0))

      size ->
        <<value::binary-size(^size), _quote_char, rest1::binary>> = rest
        {value, rest1}
    end
  end

  defp _parse_value(string) do
    _split(string, _unquoted_size(string, 0))
  end

  defp _parse_name(string) do
    _split(string, _name_size(string, 0))
  end

  # The `_*_size` functions return the size in bytes of the matching prefix, slicing the prefix out of
  # the string is considerably faster than accumulating it character by character
  defp _name_size(<<char::utf8, rest::binary>>, size) when is_name_char(char) do
    _name_size(rest, size + _char_size(char))
  end

  defp _name_size(_, size) do
    size
  end

  defp _quoted_size(<<quote_char, _::binary>>, quote_char, size) do
    size
  end

  defp _quoted_size(<<char::utf8, rest::binary>>, quote_char, size) do
    _quoted_size(rest, quote_char, size + _char_size(char))
  end

  defp _quoted_size("", _quote_char, _size) do
    nil
  end

  defp _unquoted_size(<<char::utf8, rest::binary>>, size) when char not in [?&, ?>] and not is_space(char) do
    _unquoted_size(rest, size + _char_size(char))
  end

  defp _unquoted_size(_, size) do
    size
  end

  defp _char_size(char) when char < 0x80 do
    1
  end

  defp _char_size(char) when char < 0x800 do
    2
  end

  defp _char_size(char) when char < 0x10000 do
    3
  end

  defp _char_size(_char) do
    4
  end

  defp _split(string, size) do
    <<prefix::binary-size(^size), rest::binary>> = string
    {prefix, rest}
  end

  defp _parse_tag_tail(string, tag, atts) do
    [head, suffix] = :binary.split(string, ">")

    content =
      case suffix |> skip_spaces() |> :binary.split("</#{tag}>") do
        [content, _] -> trim_trailing_spaces(content)
        [content] -> content
      end

    _close_tag_tail(tag, atts, String.ends_with?(head, "/"), content)
  end

  defp _close_tag_tail(tag, atts, closing?, suffix) do
    if closing? || void_tag?(tag) do
      {:ext, {tag, Enum.reverse(atts)}, suffix}
    else
      {:ok, {tag, Enum.reverse(atts)}, suffix}
    end
  end

  # Iterate over lines inside a tag
  # -------------------------------

  @verbatim %{verbatim: true}
  defp _parse_rest(rest, tag_tpl, lines)

  defp _parse_rest([], tag_tpl, lines) do
    _tag_append(tag_tpl, lines)
  end

  defp _parse_rest([last_line], {tag, _} = tag_tpl, lines) do
    case last_line |> skip_spaces() |> :binary.split("</#{tag}>") do
      ["", suffix] -> _append_suffix(_tag_append(tag_tpl, lines), skip_spaces(suffix))
      _ -> _tag_append(tag_tpl, [last_line | lines])
    end
  end

  defp _parse_rest([inner_line | rest], tag_tpl, lines) do
    _parse_rest(rest, tag_tpl, [inner_line | lines])
  end

  defp _append_suffix(tag, "") do
    tag
  end

  defp _append_suffix(tag, suffix) do
    [tag, suffix]
  end

  defp _tag_append(tag_tpl, lines) do
    tag_tpl
    |> Tuple.insert_at(2, Enum.reverse(lines))
    |> Tuple.insert_at(3, @verbatim)
  end
end

# SPDX-License-Identifier: Apache-2.0
