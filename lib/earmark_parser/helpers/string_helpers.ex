defmodule EarmarkParser.Helpers.StringHelpers do
  @moduledoc false

  @doc """
  Remove the leading part of a string
  """
  def behead(str, ignore) when is_integer(ignore) do
    {_pre, post} = String.split_at(str, ignore)
    post
  end

  def behead(str, leading_string) do
    behead(str, String.length(leading_string))
  end

  @doc false
  def parse_first(<<first::utf8, tail::binary>>, pattern, fun) do
    first_as_str = IO.chardata_to_string([first])
    if Regex.run(pattern, first_as_str) do
      fun.(first, tail)
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
