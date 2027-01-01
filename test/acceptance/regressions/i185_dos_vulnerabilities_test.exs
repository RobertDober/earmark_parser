# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2027 Robert Dober
defmodule Test.Acceptance.Regressions.I185DosVulnerabilitiesTest do
  use Support.AcceptanceTestCase

  describe "opening brackets" do
    test "we accept up to 10 opening brackets, balanced" do
      input = make_brackets(10)
      assert ast_from_md(input) == [p(input)]
    end

    test "we accept up to 10 opening brackets more closing" do
      input = make_brackets(10) <> "]]"
      assert ast_from_md(input) == [p(input)]
    end

    test "we accept up to 10 opening brackets, less closing" do
      input = make_brackets(10) |> String.slice(0, 18)
      assert ast_from_md(input) == [p(input)]
    end

    test "we accept up to 10 opening brackets, less of both" do
      input = make_brackets(7)
      assert ast_from_md(input) == [p(input)]
    end

    test "we accept up to 10 opening brackets, less of start" do
      input = make_brackets(10) |> String.slice(2, 20)
      assert ast_from_md(input) == [p(input)]
    end

    test "we refuse more than 10 opening brackets" do
      input = make_brackets(11)
      {:error, ast, [message]} = as_ast(input)
      assert message == {:error, 1, "Possible DoS on runaway parsing of links, input rendered verbatim"}
      assert ast == [{"p", [], ["[[[[[[[[[[[]]]]]]]]]]]"], %{}}]
    end

    defp make_brackets(n) do
      String.duplicate("[", n) <> String.duplicate("]", n)
    end
  end

  describe "em" do
    test "a non regression _" do
      input = "a_bc_d\n_e_f_g\n_hi"
      expected = p(tag("em", input))
      assert ast_from_md("_" <> input <> "_") == [expected]
    end
  end

  describe "general DoS attack on text" do
    test "just tolerated" do
      input = String.duplicate("[^âlpha]", 20)
      {:ok, ast, []} = as_ast(input)
      assert ast == [p(input)]
    end

    test "too much is too much" do
      input = String.duplicate("[^âlpha]", 21)
      {:error, ast, messages} = as_ast(input)
      assert messages == [{:error, 1, "potenial dos attack detected, not rendering line"}]
      assert ast == [p(input)]
    end
  end
end
