defmodule EarmarkParserTest do
  use ExUnit.Case

  import EarmarkParser
  doctest EarmarkParser

  defp parsed(input) do
    with {:ok, ast, []} <- as_ast(input) do
      ast
    end
  end

  describe "some basic functions" do
    test "version" do
      assert Regex.match?(~r{\A\d+\.\d+}, to_string(version()))
    end
  end
end
