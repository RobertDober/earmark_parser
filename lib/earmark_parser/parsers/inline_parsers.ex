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
          opt(["__", "."]),
          &1,
          stop_at: "_\\b",
          discard: true
        )
      ])

    star_em_parser =
      seq([
        ignore("\\*"),
        &many_up_to(
          opt(["\\*\\*", "."]),
          &1,
          stop_at: "\\*(?!\\*)",
          discard: true
        )
      ])

    parse(opt([ul_em_parser, star_em_parser]), str)
  end

  defp _em_delimiter_run(str) do
    opt([
      "(?<!\*)\*+",
      "(?<!_)_+"
    ])
  end
end

# SPDX-License-Identifier: AGPL-3.0-or-later
