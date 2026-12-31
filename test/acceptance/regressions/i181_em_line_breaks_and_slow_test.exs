# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Robert Dober
defmodule Test.Acceptance.Regressions.I185EmLineBreaksAndSlowTest do
  use Support.AcceptanceTestCase

  describe "emphasis spans line" do
    test "[Example 414](https://github.github.com/gfm/#example-414) of GFM spec, using star" do
      markdown = "*foo\nbar*"
      expected = [p(tag("em", "foo\nbar"))]
      assert ast_from_md(markdown) == expected
    end

    test "[Example 414](https://github.github.com/gfm/#example-414) of GFM spec, using ul" do
      markdown = "_foo\nbar_"
      expected = [p(tag("em", "foo\nbar"))]
      assert ast_from_md(markdown) == expected
    end
  end
end
