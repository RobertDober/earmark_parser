defmodule EarmarkParser.Parsers.InlineParsers do
  @moduledoc ~S"""
  Inline parsers using the RgxParser
  """
  import EarmarkParser.Parsers.RgxParser

  def parse_em(str) do
    ul_em_parser =
      seq([
        ignore("_"),
        &many_up_to(
          sel(["__", "."]),
          &1,
          stop_at: "_\\b",
          discard: true
        )
      ])

    star_em_parser =
      seq([
        ignore("\\*"),
        &many_up_to(
          sel(["\\*\\*", "."]),
          &1,
          stop_at: "\\*(?!\\*)",
          discard: true
        )
      ])

    case str do
      "*" <> _ ->
        if _em_left_delimiter_run(str) do
          parse(star_em_parser, str)
        end

      _ ->
        parse(ul_em_parser, str)
    end
  end

  # Defined in https://github.github.com/gfm/#delimiter-run
  # Negative Look Ahead Assertions Avoid Backtracking ™
  defp _em_delimiter_run do
    "(?:(?<!\\*)\\*+(?!\\*)|(?<!_)_+(?!_))"
  end

  # Defined in https://github.github.com/gfm/#left-flanking-delimiter-run 
  defp _em_left_delimiter_run(str) do
    sel(
      [
        # debug(_em_delimiter_run() <> "(?![[:space:][:punct:]]|$)", "em_left_1"),
        _em_delimiter_run() <> "(?![[:space:][:punct:]]|$)",
        debug("(?<=^|[[:punct:][:blank:]])" <> _em_delimiter_run() <> "(?![[:blank:]]|$)", "em_left_2")
        # "(?<=^|[[:punct:][:blank:]]|^)" <> _em_delimiter_run() <> "(?![[:blank:]]|$)"
      ],
      str
    )
  end

  # Defined in https://github.github.com/gfm/#right-flanking-delimiter-run
  # defp _em_right_delimiter_run(str) do
  #   sel(
  #     [
  #       "(?<![[:blank:]]|^)" <> _em_delimiter_run() <> "(?>[[:blank:][:punct:]]|$)",
  #       "(?<![[:blank:][:punct:]]|^)" <> _em_delimiter_run()
  #     ],
  #     str
  #   )
  # end
end

# SPDX-License-Identifier: AGPL-3.0-or-later
