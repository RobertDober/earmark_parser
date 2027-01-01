defmodule EarmarkParser.Helpers.RgxParser do
  import EarmarkParser.Helpers.StringHelpers, only: [behead: 2]

  @moduledoc ~S"""
  Simplifying parsing with regular expressions and combinators

  This module provides simpe parsing functions defined by regular expressions
  that **must** be anchored at the start of a string `\A` (or `^` unless
  multiline matching is enabled)

  All these function expect two positional arguments, the first being a regex or an atom (which is
  converted to a character class regex, e.g. `:alpha` => `~r{\A[[:alpha:]]}` or alternatively a _parser_.

  A _parser_ is simply a function that takes a string as its single argument and returns either a pair of
  the remaining input and the parsed input, in the case it succeeds, or nil.

  While one can provide any such function, the usecase here is to allow _combinators_ to be written a
  follows:

  **N.B.** The following code would not compile as we cannot have captures inside captures!

  ```elixir
    id_parser = &seq([:alpha, &many(&opt([~r/\A_/, :alnum], &1), &1, min: 0)], &1)
  ```

  Although we could define the inner captures as local variables it would be convenient to write the parser as
  one expression.

  Enter the one argument version of each function, which just returns its own capture and therefore a _parser_.

      iex(1)> assert is_function(parse(:alpha))

      iex(2)> many(parse(:alpha), "a")
      {"", "a"}

  """

  @type parser_t :: (String.t() -> result_t())
  @type pattern_t :: Regex.t() | atom() | parser_t()
  @type result_t :: nil | {String.t(), String.t()}

  @doc ~S"""
  This function either parses a string with an anchored regex or an anchored posix
  class regex (indicated by an atom) or, and this is important to allow for the construction
  of combinators with a _parser_, that is a function taking a string and returning a `resul_t()`
  tuple

  The best way to have anchored, multiline string and utf8 compliant regexen is to pass in a string which will be
  combined as follows.

  ```elixir
    s -> Regex.compile!("\A#{s}", "um")
  ```
  Pass in a regex if you are afraid of the performance hit of the compilation, note however if you create a parser
  with a capture (implicit and explicit) the compilation happens only once for this parser.

  - Safest and easiest way to parse/create a parser, pass in a string

      iex(3)> parse("é", "été")
      {"té", "é"}

  **N.B** that even multiline strings are anchored

      iex(4)> parse("[[:alnum:]]+", "c'est\nla vie")
      {"'est\nla vie", "c"}


  - Rgx must be anchored at the beginning `\A` or `^` should do the trick, if you do not anchor
    the rgx unexpected things might happen.

      iex(5)> parse(~r{\A[[:alnum:]]+}, "hello world")
      {" world", "hello"}

      iex(6)> parse(~r{\A[[:alnum:]]+}, " world")
      nil

  - If we use an atom it will just be compiled into a posix charclass, therefore the two following examples are
    identical to the two above

      iex(7)> parse(:alnum, "a")
      {"", "a"}


      iex(8)> parse(:alnum, " ")
      nil

   - However we can use a function to parse too 

      iex(9)> parser = &parse(:alnum, &1) 
      ...(9)> parse(parser, "monde")
      {"onde", "m"}
  """
  @spec parse(pattern_t(), binary()) :: result_t()
  def parse(rgx, input)

  def parse(str, input) when is_binary(str) do
    rgx = Regex.compile!("\\A#{str}", "mu")
    # {input, rgx}  |>  IO.inspect(label: "\n<<<parse: ")
    #  |> IO.inspect(label: "\n>>>parse: ")
    _parse_rgx(rgx, input)
  end

  def parse(rgx, input) when is_atom(rgx) do
    parse(~r{\A[[:#{rgx}:]]}mu, input)
  end

  def parse(%Regex{} = rgx, input) do
    case Regex.run(rgx, input) do
      [match | _] -> {behead(input, match), match}
      nil -> nil
    end
  end

  def parse(fun, input) when is_function(fun) do
    fun.(input)
  end

  defp _parse_rgx(rgx, input) do
    case Regex.run(rgx, input) do
      [match | _] -> {behead(input, match), match}
      nil -> nil
    end
  end

  @doc ~S"""

  As a convience all the **public** functions in this module return
  a partial application to themselves if input is missing, hence the 
  above also can be written as follows

      iex(10)> parse(parse(:alnum), "yeah")
      {"eah", "y"} 

  """
  @spec parse(pattern_t()) :: parser_t()
  def parsr(rgx)

  def parsr(str) when is_binary(str) do
    rgx = Regex.compile!("\\A#{str}", "mu")
    &_parse_rgx(rgx, &1)
  end

  def parse(atom) when is_atom(atom) do
    &_parse_rgx(~r{\A[[:#{atom}:]]}mu, &1)
  end

  def parse(rgx) do
    &parse(rgx, &1)
  end

  @doc ~S"""
  Exactly like `parse` but ignores parsed part

      iex(11)> ignore(:space, " hello")
      {"hello", ""}

      iex(12)> ignore(:space, "hello")
      nil
    
  """
  @spec ignore(pattern_t(), String.t()) :: result_t()
  def ignore(rgx, input) do
    case parse(rgx, input) do
      nil -> nil
      {rest, _} -> {rest, ""}
    end
  end

  @doc ~S"""
  Again just returning the parser, corresponding to the capture


      iex(13)> ignore(:space).(" ")
      {"", ""}

  """
  @spec ignore(pattern_t()) :: parser_t()
  def ignore(rgx) do
    &ignore(rgx, &1)
  end

  @doc false
  def dbg(parser, name \\ "anon") do
    fn input ->
      IO.inspect(input, label: "\n>>> " <> name)

      parse(parser, input)
      |> IO.inspect(label: "\n<<< " <> name)
    end
  end

  @doc """
  Like a peg combinator many

      iex(14)> many(~r{\\A[[:digit:]]}, "12")
      {"", "12"}

  we can express posix simply with an atom

      iex(15)> many(:alnum, "4medable TM: Stromae")
      {" TM: Stromae", "4medable"}

  we need at least one match

      iex(16)> many(:digit, "hello")
      nil

  we can set min to 0 however

      iex(17)> many(:digit, "hello", min: 0)
      {"hello", ""}

  or we can set it higher

      iex(18)> many(:digit, "42", min: 2)
      {"", "42"}

      iex(19)> many(:digit, "4 2", min: 2)
      nil

  """
  def many(rgx) do
    &many(rgx, &1, min: 1)
  end

  def many0(rgx) do
    &many(rgx, &1, min: 0)
  end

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

  @spec many_up_to(pattern_t(), String.t(), Keyword.t()) :: result_t()
  def many_up_to(rgx, input, options) do
    min = Keyword.get(options, :min, 1)
    stop_at = Keyword.fetch!(options, :stop_at)
    discard = Keyword.get(options, :discard, false)
    dbg = Keyword.get(options, :dbg)
    max = Keyword.get(options, :max, 0)

    if max > 0 && min > max do
      raise ArgumentError, "min > max, parser cannot succeed"
    end

    _dbg(input, dbg, ">>>")
    _many_up_to(rgx, input, min, max, stop_at, discard, dbg)
  end

  defp _many_up_to(rgx, input, min, max, stop_at, discard, dbg, result \\ [])
  # If we run into end of input without having seen the stop at we must fail
  defp _many_up_to(_, "", _, _, _, _, _, _) do
    nil
  end

  defp _many_up_to(_rgx, input, _min, 1, stop_at, discard, _dbg, result) do
    case parse(stop_at, input) do
      nil -> nil
      stop_parsed -> _stop_many_up_to(discard, stop_parsed, result)
    end

    {input, IO.chardata_to_string(result)}
  end

  # If min < 1 we can succeed if we are looking at stop_at
  defp _many_up_to(rgx, input, min, max, stop_at, discard, dbg, result) when min < 1 do
    case parse(stop_at, input) do
      nil -> _continue_many_up_to(rgx, input, min, max, stop_at, discard, dbg, result)
      stop_parsed -> _stop_many_up_to(discard, stop_parsed, result)
    end
  end

  defp _many_up_to(rgx, input, min, max, stop_at, discard, dbg, result) do
    case parse(rgx, input) do
      nil -> nil
      {rest, parsed} -> _many_up_to(rgx, rest, min - 1, max, stop_at, discard, dbg, [result, parsed])
    end
    |> _dbg(dbg, ">>>")
  end

  defp _dbg(result, dbg, pfx)

  defp _dbg(result, nil, _) do
    result
  end

  defp _dbg(result, name, pfx) do
    result |> IO.inspect(label: "\n" <> pfx <> name)
  end

  defp _continue_many_up_to(rgx, input, min, max, stop_at, discard, dbg, result) do
    case parse(rgx, input) do
      nil -> nil
      {rest, parsed} -> _many_up_to(rgx, rest, min - 1, max - 1, stop_at, discard, dbg, [result, parsed])
    end
  end

  defp _stop_many_up_to(discard, stop_parsed, result)

  defp _stop_many_up_to(true, {rest, _}, result) do
    {rest, IO.chardata_to_string(result)}
  end

  defp _stop_many_up_to(false, {rest, parsed}, result) do
    {rest, IO.chardata_to_string([result, parsed])}
  end

  @doc ~S"""
  Succeeds with the first optional parser

      iex(20)> opt([:digit, :blank], " 4")
      {"4", " "}

  """
  def opt(regexen) do
    &opt(regexen, &1)
  end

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

      iex(21)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_a")
      {"", "_a"}

      iex(22)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_a4 rest")
      {" rest", "_a4"}

      iex(23)> seq([~r{\A_}, :alpha, ~r{\A[[:alnum:]]*}], "_4 rest")
      nil

  Sometimes we need `many` instead of repetion, either because we want the regexen not
  to become overly complicated or because we need to avoid a `SystemLimitError`

      iex(24)> name_parser = seq([:alpha, many0(
      ...(24)>   opt([:alnum, ~r{\A_}]))]) 
      ...(24)> assert name_parser.("a") == {"", "a"}
      ...(24)> assert name_parser.("a_3!") == {"!", "a_3"}

  """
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

  @doc ~S"""
  The `seq/1` function is not parsing but returning a parser, this is
  very useful to combine parsers as shown above, and is analogous to
  the 

  """
  @spec seq(list(pattern_t())) :: parser_t()
  def seq(regexen) do
    &seq(regexen, &1, [])
  end

  defp _tos(chardata) do
    IO.chardata_to_string(chardata)
  end
end

# SPDX-License-Identifier: Apache-2.0
