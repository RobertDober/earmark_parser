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

  describe "many_up_to" do
    test "stopping at and keeping it" do
      assert many_up_to(~r/\A[[:alpha:]]/, "bcdaax", stop_at: "a") == {"ax", "bcda"}
    end

    test "stopping at and removing it" do
      assert many_up_to(~r/\A[[:alpha:]]/, "bcdaax", stop_at: "a", discard: true) == {"ax", "bcd"}
    end

    test "min requirement not satisfied -> stop_at ignored" do
      assert many_up_to(~r/\A[[:alpha:]]/, "bcdaax", stop_at: "a", discard: true, min: 4) == {"x", "bcda"}
    end

    test "min requirement w/o match -> fails" do
      assert many_up_to(~r/\A[[:alpha:]]/, "bcd a", stop_at: "a", min: 4) == nil
    end

    test "max cuts off" do
      assert many_up_to(~r/\A[[:alpha:]]/, "bcdxaa", stop_at: "a", max: 4) == {"aa", "bcdx"}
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
