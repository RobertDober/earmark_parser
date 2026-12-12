defmodule Test.Acceptance.Ast.RegexSyslimitTest do
  use ExUnit.Case, async: true

  import EarmarkParser, only: [as_ast: 1]

  describe "em regex" do
    @expected_odd [
      {"p", [],
       [
         "_a",
         {"strong", [],
          [
            {"strong", [],
             [
               {"strong", [],
                [
                  {"strong", [],
                   [
                     {"strong", [], [{"strong", [], [{"strong", [], ["_"], %{}}], %{}}], %{}}
                   ], %{}}
                ], %{}}
             ], %{}}
          ], %{}},
         "b"
       ], %{}}
    ]

    test "maybe not completely Common Mark ;) but that's how it works now" do
      input = "_a" <> String.duplicate("_", 29) <> "b"
      expected = @expected_odd

      {:ok, ^expected, []} = as_ast(input)
    end

    test "27 like 29" do
      input = "_a" <> String.duplicate("_", 29) <> "b"
      expected = @expected_odd

      {:ok, ^expected, []} = as_ast(input)
    end

    @expected_even [
            {"p", [],
             [
               "_a",
               {"strong", [],
                [
                  {"strong", [],
                   [
                     {"strong", [],
                      [
                        {"strong", [],
                         [
                           {"strong", [],
                            [{"strong", [], [{"em", [], ["__"], %{}}], %{}}], %{}}
                         ], %{}}
                      ], %{}}
                   ], %{}}
                ], %{}},
               "b"
             ], %{}}
          ]

    test "even outcome" do
      input = "_a" <> String.duplicate("_", 28) <> "b"
      expected = @expected_even

      {:ok, ^expected, []} = as_ast(input)
    end

    @tag :wip 
    test "criticial limit (using _)" do
      input = "_a" <> String.duplicate("_", 31) <> "b"

      {:ok, _, []} = as_ast(input)
    end

    test "criticial limit (using *)" do
      input = "*a" <> String.duplicate("*", 31) <> "b"

      {:ok, _, []} = as_ast(input)
    end


    test "criticial limit (using *, and lots at end)" do
      input = "*a" <> String.duplicate("*", 31) <> "b*****************************"

      {:ok, _, []} = as_ast(input)
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
