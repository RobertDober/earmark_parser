defmodule Test.Acceptance.Inline.Em.Gfm01Test do
  @moduledoc ~S"""
  This test checks conformance with [GFM Spec for <em> Rule 1](https://github.github.com/gfm/#emphasis-and-strong-emphasis)
  """
  use Support.AcceptanceTestCase

  describe "Rule 1" do
    test "Example [360](https://github.github.com/gfm/#example-360)" do
      assert ast_from_md("*foo bar*") == [p(tag("em", "foo bar"))]
    end

    test "Example [361](https://github.github.com/gfm/#example-361)" do
      assert ast_from_md("a * foo bar*") == [p("a * foo bar*")]
    end

    test "Example [362](https://github.github.com/gfm/#example-362)" do
      assert ast_from_md(~S{a*"foo"*}) == [p("a*&quot;foo;&quot;*")]
    end
  end
end

# SPDX-License-Identifier: Apache-2.0
