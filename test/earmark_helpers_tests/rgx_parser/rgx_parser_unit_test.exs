defmodule Test.EarmarkHelpersTests.RgxParser.RgxParserUnitTest do
  
  use ExUnit.Case
  import EarmarkParser.Helpers.RgxParser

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
end
# SPDX-License-Identifier: Apache-2.0
