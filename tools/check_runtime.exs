#!/usr/bin/env elixir

# poc_earmark_parser.exs  —  mix run poc_earmark_parser.exs
defmodule CheckRuntime do
  def timed(input) do
    me = self()
    {pid, ref} = spawn_monitor(fn ->
      t0 = System.monotonic_time(:microsecond)
      EarmarkParser.as_ast(input)
      send(me, {:done, System.monotonic_time(:microsecond) - t0})
    end)
    receive do {:done, us} -> Process.demonitor(ref, [:flush]); Float.round(us/1_000_000, 3)
    after 30_000 -> Process.exit(pid, :kill); :timeout_30s end
  end
end

for {name, g} <- [
  {"emphasis",  fn n -> String.duplicate("_a", n) end},
  {"brackets",  fn n -> String.duplicate("[", n) <> String.duplicate("]", n) end},
  {"autolink",  fn n -> String.duplicate("<http://", n) end},
  {"footnote",  fn n -> String.duplicate("[^a]", n) end},
  {"link_ref",  fn n -> String.duplicate("[a]", n) end}
] do
  IO.puts(name)
  # for n <- [500, 1000, 2000, 4000] do
  for n <- [500, 1000] do
    i = g.(n)
    IO.puts("  bytes=#{byte_size(i)} time=#{inspect CheckRuntime.timed(i)}")
  end
end
