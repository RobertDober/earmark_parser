defmodule Test.EarmarkHelpersTests.RgxParser.RgxParserUnitTest do
  use ExUnit.Case
  import EarmarkParser.Helpers.RgxParser
  alias EarmarkParser.Helpers.RgxParser, as: P

  describe "many" do
    test "many with symbol" do
      assert many(:digit, "23") == {"", "23"}
    end

    test "many with rgx" do
      assert many(~r{\A[[:digit:]]}, "23") == {"", "23"}
    end
  end

  describe "utf8" do
    test "été" do
      assert parse("é", "été") == {"té", "é"}
    end
  end

  describe "underline _em_" do
    @tag :debugging
    test "multiline" do
      parse(ul_em_parser(), "_foo\nbar_")
      |> IO.inspect(label: "\nRESULT:")
    end
  end

  defp ul_em_parser do
    P.seq([
      P.ignore("_") |> P.dbg("ignore _"),
      &P.many_up_to(
        P.opt(["__", ".", "\n"]) |> P.dbg("opt"),
        &1,
        stop_at: "_\\b",
        discard: true,
        dbg: "many_up_to"
      )
    ])
  end
end

# SPDX-License-Identifier: Apache-2.0
