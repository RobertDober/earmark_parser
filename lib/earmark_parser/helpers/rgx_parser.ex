defmodule EarmarkParser.Helpers.RgxParser do
  import EarmarkParser.Helpers.StringHelpers, only: [behead: 2]

  @moduledoc ~S"""
  Simplifying parsing with regular expressions
  """

  @type parser_t :: (String.t() -> result_t())
  @type pattern_t :: Regex.t() | atom() | parser_t()
  @type result_t :: nil | {String.t(), String.t()}

  @doc ~S"""
  This function either parses a string with an anchored regex or an anchored posix
  class regex (indicated by an atom) or, and this is important to allow for the construction
  of combinators with a _parser_, that is a function taking a string and returning a `resul_t()`
  tuple

  - Rgx must be anchored at the beginning `\A` or `^` should do the trick, if you do not anchor
    the rgx unexpected things might happen.

        iex(1)> parse(~r{\A[[:alnum:]]+}, "hello world")
        {" world", "hello"}

        iex(2)> parse(~r{\A[[:alnum:]]+}, " world")
        nil

  - If we use an atom it will just be compiled into a posix charclass, therefore the two following examples are
    identical to the two above

        iex(3)> parse(:alnum, "a")
        {"", "a"}
  

        iex(4)> parse(:alnum, " ")
        nil

   - However we can use a function to parse too 

          iex(5)> parser = &parse(:alnum, &1) 
          ...(5)> parse(parser, "monde")
          {"onde", "m"}

   - As a convience all the **public** functions in this module return
     a partial application to themselves if input is missing, hence the 
     above also can be written as follows

          iex(6)> parse(parse(:alnum), "yeah")
          {"eah", "y"} 

  """
  @spec parse(pattern_t()) :: parser_t()
  def parse(rgx), do: &parse(rgx, &1)

  @spec parse(pattern_t(), binary()) :: result_t()
  def parse(rgx, input)

  def parse(rgx, input) when is_atom(rgx) do
    parse(~r{\A[[:#{rgx}:]]}, input)
  end

  def parse(%Regex{}=rgx, input) do
    case Regex.run(rgx, input) do
      [match | _] -> {behead(input, match), match}
      nil -> nil
    end
  end

  def parse(fun, input) when is_function(fun), do: fun.(input)

  @doc """
  Like a peg combinator many

        iex(7)> many(~r{\\A[[:digit:]]}, "12")
        {"", "12"}

  we can express posix simply with an atom

        iex(8)> many(:alnum, "4medable TM: Stromae")
        {" TM: Stromae", "4medable"}

  we need at least one match

        iex(9)> many(:digit, "hello")
        nil

  we can set min to 0 however

        iex(10)> many(:digit, "hello", min: 0)
        {"hello", ""}

  or we can set it higher

        iex(11)> many(:digit, "42", min: 2)
        {"", "42"}

        iex(12)> many(:digit, "4 2", min: 2)
        nil

  """
  def many(rgx), do: &many(rgx, &1, min: 1)

  def many0(rgx), do: &many(rgx, &1, min: 0)
  @spec many(pattern_t(), String.t()) :: result_t()
  def many(rgx, input, opts \\ []) do
    min = Keyword.get(opts, :min, 1)
    _many(rgx, input, min, [])
  end

  defp _many(rgx, input, min, result)

  defp _many(_rgx, "", min, _result) when min > 0 do
    nil
  end

  defp _many(_rgx, "", _min, result) do
    {"", _tos(result)}
  end

  defp _many(rgx, input, min, result) do
    case parse(rgx, input) do
      nil ->
        if min > 0 do
          nil
        else
          {input, _tos(result)}
        end

      {rest, parsed} ->
        _many(rgx, rest, min - 1, [result, parsed])
    end
  end

  defp _tos(chardata) do
    IO.chardata_to_string(chardata)
  end

  @doc ~S"""
  Succeeds with the first optional parser

        iex(13)> opt([:digit, :blank], " 4")
        {"4", " "}

  """
  def opt(regexen), do: &opt(regexen, &1)

  @spec opt(list(pattern_t()), String.t()) :: result_t()
  def opt(regexen, input)

  def opt([], _) do
    nil
  end

  def opt([h | t], input) do
    case parse(h, input) do
      nil -> opt(t, input)
      {_, _} = result -> result
    end
  end

  @doc ~S"""
  Only succeeds if all patterns match in sequence

        iex(14)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_a")
        {"", "_a"}

        iex(15)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_a4 rest")
        {" rest", "_a4"}

        iex(16)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_4 rest")
        nil

  Sometimes we need `many` instead of repetion, either because we want the regexen not
  to become overly complicated or because we need to avoid a `SystemLimitError`

        iex(17)> name_parser = seq([:alpha, many0(
        ...(17)>   opt([:alnum, ~r{\A_}]))]) 
        ...(17)> assert name_parser.("a") == {"", "a"}
        ...(17)> assert name_parser.("a_3!") == {"!", "a_3"}

  """

  def seq(regexen), do: &seq(regexen, &1, [])
  @spec seq(list(pattern_t()), String.t(), list()) :: result_t()
  def seq(regexen, input, result \\ [])

  def seq([], input, result) do
    {input, _tos(result)}
  end

  def seq([h | t], input, result) do
    case parse(h, input) do
      nil -> nil
      {rest, parsed} -> seq(t, rest, [result, parsed])
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
