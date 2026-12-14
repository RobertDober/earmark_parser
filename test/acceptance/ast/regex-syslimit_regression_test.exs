defmodule Test.Acceptance.Ast.RegexSyslimitRegressionTest do
  use ExUnit.Case

  import EarmarkParser, only: [as_ast: 1]

  describe "the current behavior can changed according to GFM/Common Mark behavior," do
    test "but for now we have this" do
      {:ok, ast, []} = as_ast("_a______b") 
      assert ast == [{"p", [], ["_a", {"strong", [], ["__"], %{}}, "b"], %{}}]
    end

    test "and this" do
      #                          1234
      {:ok, ast, []} = as_ast("*a****b")
      assert ast == [{"p", [], [{"em", [], ["a", {"em", [], ["*"], %{}}], %{}}, "b"], %{}}]
    end
  end
  
end
# SPDX-License-Identifier: Apache-2.0
