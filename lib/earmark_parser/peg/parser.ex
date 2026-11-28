defmodule EarmarkParser.Peg.Parser do
  use EarmarkParser.Peg.Types

  @moduledoc ~S"""
  Representing a peg parser

  It, when called with a peg struct returns either {:ok, updated_peg_struct} or
  {:error, message} or :fail

  There is an important distinction between :error and :fail. The more common, by
  a great margin, conditon is :fail. It occurs e.g. if a parser that parses integers
  does not find a sign or digit.

  Howerver imagine an option combinator (a parser that parses with the first parser
  it is provides, implementing alternatives `|`) which shall parse an integer and a string.

  Assuming the input is "a" it shall get a :fail from both alternative parsers. However
  on the input "+ a" it shall get an :error with an appropriate message from the int parser
  which it will bubble up for better error messages.

  Of course error handling is a complicated issue and this is only a simple mechanism to
  handle simple error cases.

  A parser can also have a name, which is used in the peg struct's stack entry. Primitive
  well tested parsers will not have a name and it is up to the user what she wants to see
  in the stack, which will impact error messages and debugging.

  """

  defstruct name: nil, parse_fn: nil

  @type t :: %__MODULE__{name: maybe(String.t()), parse_fn: parse_fn_t()}

  @spec new(parse_fn_t(), Atom.t()) :: t()
  def new(parse_fn, name)
  def new(parse_fn, name) when is_atom(name) do
    %__MODULE__{parse_fn: parse_fn, name: name}
  end
  @spec new(parse_fn_t()) :: t()
  def new(parse_fn)
end

# SPDX-License-Identifier: Apache-2.0
