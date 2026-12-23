#!/usr/bin/env elixir

Mix.install([
  {:jason, "~> 1.4"}
])

defmodule Main do
  def run do
    entities()
    |> Stream.map(&extract/1)
    |> Enum.join(",\n")
    |> IO.puts()
  end

  defp entities do
    Jason.decode!(File.read!("assets/entities.json"))
  end

  defp extract({entity, desc}) do
    [
     quoted(entity),
      extracte_codepoints(desc)
    ]
    |> Enum.join(" => ")
  end

  defp extracte_codepoints(desc) do
    desc
    |> Map.get("codepoints")
    |> inspect()
  end


  defp quote do
    "\u0022"
  end

  defp quoted(str) do
    [quote(), str, quote()] |> Enum.join()
  end
end

Main.run()
