defmodule EarmarkParser.Helpers.HtmlParser do
  @moduledoc false

  import EarmarkParser.LineScanner, only: [void_tag?: 1]

  def parse_html(lines)

  def parse_html([tag_line | rest]) do
    case _parse_tag(tag_line) do
      {:ok, tag, ""} -> [_parse_rest(rest, tag, [])]
      {:ok, tag, suffix} -> [_parse_rest(rest, tag, [suffix])]
      {:ext, tag, ""} -> [_parse_rest(rest, tag, [])]
      {:ext, tag, suffix} -> [_parse_rest(rest, tag, []), [suffix]]
    end
  end

  # Parse One Tag
  # -------------

  defguardp is_space(char) when char in [?\s, ?\t, ?\n, ?\v, ?\f, ?\r]

  # Any non ASCII character is allowed in names, matching with `utf8` assures that we never
  # split a multibyte character
  defguardp is_name_char(char)
            when char in ?a..?z or char in ?A..?Z or char in ?0..?9 or char in [?-, ?_] or char > 127

  # Are leading and trailing "-"s ok?
  defp _parse_tag(string) do
    <<?<, rest::binary>> = _skip_spaces(string)

    case _parse_name(rest) do
      {tag, rest1} when tag != "" -> _parse_atts(_skip_spaces(rest1), tag, [])
    end
  end

  defp _parse_atts(string, tag, atts) do
    case _parse_name(string) do
      {"", _} ->
        _parse_tag_tail(string, tag, atts)

      {name, rest} ->
        {value, rest1} = _parse_att_value(_skip_spaces(rest), name)
        _parse_atts(_skip_spaces(rest1), tag, [{name, value} | atts])
    end
  end

  # An attribute without a value, e.g. `disabled`, has its name as value
  defp _parse_att_value(<<?=, rest::binary>>, _name) do
    rest |> _skip_spaces() |> _parse_value()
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
        <<value::binary-size(size), _quote_char, rest1::binary>> = rest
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
    <<prefix::binary-size(size), rest::binary>> = string
    {prefix, rest}
  end

  defp _skip_spaces(<<char, rest::binary>>) when is_space(char) do
    _skip_spaces(rest)
  end

  defp _skip_spaces(string) do
    string
  end

  defp _parse_tag_tail(string, tag, atts) do
    tag_tail = ~r{\A .*? (/?)> \s* (.*) \z}x

    case Regex.run(tag_tail, string) do
      [_, closing, suffix] ->
        suffix1 = String.replace(suffix, ~r{\s*</#{tag}>.*}, "")
        _close_tag_tail(tag, atts, closing != "", suffix1)
    end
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
    case Regex.run(~r{\A\s*</#{tag}>\s*(.*)}, last_line) do
      nil -> _tag_append(tag_tpl, [last_line | lines])
      [_, ""] -> _tag_append(tag_tpl, lines)
      [_, suffix] -> [_tag_append(tag_tpl, lines), suffix]
    end
  end

  defp _parse_rest([inner_line | rest], tag_tpl, lines) do
    _parse_rest(rest, tag_tpl, [inner_line | lines])
  end

  defp _tag_append(tag_tpl, lines) do
    tag_tpl
    |> Tuple.insert_at(2, Enum.reverse(lines))
    |> Tuple.insert_at(3, @verbatim)
  end
end

# SPDX-License-Identifier: Apache-2.0
