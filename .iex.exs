import EarmarkParser

defmodule Testing do
  def as(n), do: String.duplicate("_a", n)
  def rgx, do: ~r/\A _ .* _ (.*)/ux
  def parse(n), do: Regex.run(rgx(), as(n))
  def autolink_rgx(), do: ~r/\A < ( [^ >]+ (@|:\/) [^ >]+ )>/ux
end

import Testing
