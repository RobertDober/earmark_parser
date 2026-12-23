defmodule Test.Unit.HtmlEntitiesTest do

  use ExUnit.Case, async: true

  import EarmarkParser.HtmlEntities

  tests =
    [
    {"&vcy;",  "\u{00432}"},
    ]

  describe "some random entities" do
    tests
    |> Enum.map(fn {entity, unicode} ->
      name = "testing #{entity}"
      result = get_entity_str(entity) 
      test name do
        assert unquote(Macro.escape(result)) == unquote(Macro.escape(unicode))
      end
    end)
  end
  
end
# SPDX-License-Identifier: Apache-2.0
