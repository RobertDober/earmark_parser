defmodule EarmarkParser.Peg.Types do
  @moduledoc false

  defmacro __using__(_opts \\ []) do
    quote do
      alias EarmarkParser.Peg, as: Peg

      @type maybe(t) :: nil | t

      @type parse_result_t :: {:ok, Peg.t()} | {:error, non_neg_integer(), maybe(String.t())} | :fail
      @type parse_fn_t :: (Peg.t() -> parse_result_t())
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
