
# EarmarkParser A Pure Elixir Markdown Parser

[![CI](https://github.com/robertdober/earmark_parser/actions/workflows/elixir.yml/badge.svg)](https://github.com/robertdober/earmark_parser/actions/workflows/elixir.yml)
[![Coverage Status](https://coveralls.io/repos/github/RobertDober/earmark_parser/badge.png?branch=master)](https://coveralls.io/github/RobertDober/earmark_parser?branch=master)
[![Hex.pm](https://img.shields.io/hexpm/v/earmark_parser.svg)](https://hex.pm/packages/earmark_parser)
[![Hex.pm](https://img.shields.io/hexpm/dw/earmark_parser.svg)](https://hex.pm/packages/earmark_parser)
[![Hex.pm](https://img.shields.io/hexpm/dt/earmark_parser.svg)](https://hex.pm/packages/earmark_parser)


## Table Of Contents

- [Table Of Contents](#table-of-contents)
- [Usage](#usage)
  - [EarmarkParser](#earmarkparser)
- [Disclaimer About Untrusted Input](#disclaimer-about-untrusted-input)
  - [API](#api)
    - [EarmarkParser.as_ast](#earmarkparseras_ast)
    - [Options](#options)
- [Supports](#supports)
- [Extensions](#extensions)
  - [Links](#links)
    - [Links supported by default](#links-supported-by-default)
    - [Autolinks](#autolinks)
    - [Additional link parsing via options](#additional-link-parsing-via-options)
    - [Pure links](#pure-links)
    - [Wikilinks...](#wikilinks)
  - [Sub and Sup HTML Elements](#sub-and-sup-html-elements)
  - [Mathematical expressions](#mathematical-expressions)
    - [Inline expressions](#inline-expressions)
    - [Expressions as blocks](#expressions-as-blocks)
  - [Github Flavored Markdown](#github-flavored-markdown)
    - [Strike Through](#strike-through)
    - [GFM Tables](#gfm-tables)
    - [Syntax Highlighting](#syntax-highlighting)
    - [Footnotes](#footnotes)
    - [Breaks](#breaks)
    - [Enabling **all** options that are disabled by default](#enabling-all-options-that-are-disabled-by-default)
    - [Tables](#tables)
    - [HTML Blocks](#html-blocks)
    - [HTML Comments](#html-comments)
    - [Lists](#lists)
  - [Adding Attributes with the IAL extension](#adding-attributes-with-the-ial-extension)
    - [To block elements](#to-block-elements)
    - [To links or images](#to-links-or-images)
- [Limitations](#limitations)
- [Annotations](#annotations)
  - [Annotated Paragraphs](#annotated-paragraphs)
  - [Annotated HTML elements](#annotated-html-elements)
  - [Commenting your Markdown](#commenting-your-markdown)
  - [EarmarkParser.as_ast/2](#earmarkparseras_ast2)
  - [EarmarkParser.version/0](#earmarkparserversion0)
- [Contributing](#contributing)
  - [mix format](#mix-format)
  - [Editing README](#editing-readme)
- [Author](#author)
- [LICENSE](#license)

## Usage

### EarmarkParser


## Disclaimer About Untrusted Input

Although we try to make as many checks as possible, Markdown is **Inherently Insecure**

If you process untrusted input be sure to be in a sandboxed environnement.

This Parser is also not yet very secure concerning DoS attacks (WIP)

### API

#### EarmarkParser.as_ast

This is the structure of the result of `as_ast`.

    {:ok, ast, []}                   = EarmarkParser.as_ast(markdown)
    {:ok, ast, deprecation_messages} = EarmarkParser.as_ast(markdown)
    {:error, ast, error_messages}    = EarmarkParser.as_ast(markdown)

For examples see the functiondoc below.

**N.B.** `EarmarkParser` has been imported into the doctests, hence
`as_ast` is `EarmarParser.as_ast` and `parsed` is implemented in
the tests as

```elixir
  defp parsed(input), do: with {:ok, ast, []} <- as_ast(input), do: ast
```

#### Options

Options can be passed into `as_ast/2` according to the documentation of `EarmarkParser.Options`.

    {status, ast, errors} = EarmarkParser.as_ast(markdown, options)

## Supports

Standard [Gruber markdown][gruber].

[gruber]: <http://daringfireball.net/projects/markdown/syntax>

## Extensions

### Links

#### Links supported by default

##### Oneline HTML Link tags

```elixir
    iex(1)> parsed(~s{<a href="href">link</a>})
    [{"a", [{"href", "href"}], ["link"], %{verbatim: true}}]
```

##### Markdown links

New style ...

```elixir
    iex(2)> parsed(~s{[title](destination)})
    [{"p", [], [{"a", [{"href", "destination"}], ["title"], %{}}], %{}}]
```

and old style

```elixir
    iex(3)> parsed("[foo]: /url \"title\"\n\n[foo]\n")
    [{"p", [], [{"a", [{"href", "/url"}, {"title", "title"}], ["foo"], %{}}], %{}}]
```

#### Autolinks

```elixir
    iex(4)> parsed("<https://elixir-lang.com>")
    [{"p", [], [{"a", [{"href", "https://elixir-lang.com"}], ["https://elixir-lang.com"], %{}}], %{}}]
```

#### Additional link parsing via options


#### Pure links

**N.B.** that the `pure_links` option is `true` by default

```elixir
    iex(5)> parsed("https://github.com")
    [{"p", [], [{"a", [{"href", "https://github.com"}], ["https://github.com"], %{}}], %{}}]
```

But can be deactivated

```elixir
    iex(6)> as_ast("https://github.com", pure_links: false)
    {:ok, [{"p", [], ["https://github.com"], %{}}], []}
```


  #### Wikilinks...

  are disabled by default

```elixir
    iex(7)> parsed("[[page]]")
    [{"p", [], ["[[page]]"], %{}}]
```

  and can be enabled

```elixir
    iex(8)> as_ast("[[page]]", wikilinks: true)
    {:ok, [{"p", [], [{"a", [{"href", "page"}], ["page"], %{wikilink: true}}], %{}}], []}
```


### Sub and Sup HTML Elements

This feature is not enabled by default but can be enabled with the option `sub_sup: true`

Therefore we will get

```elixir
    iex(9)> parsed("H~2~O or a^n^ + b^n^ = c^n^")
    [{"p", [], ["H~2~O or a^n^ + b^n^ = c^n^"], %{}}]
```

But by specifying `sub_sup: true`

```elixir
    iex(10)> as_ast("H~2~O or a^n^ + b^n^ = c^n^", sub_sup: true)
    {:ok, [{"p", [], ["H", {"sub", [], ["2"], %{}}, "O or a", {"sup", [], ["n"], %{}}, " + b", {"sup", [], ["n"], %{}}, " = c", {"sup", [], ["n"], %{}}], %{}}], []}
```

### Mathematical expressions

> Note: math syntax within Markdown is not standardized, so this option is a subject to change in future releases.

This feature is not enabled by default but can be enabled with the option `math: true`.

When enabled, LaTeX formatted math can be written within Markdown. For more information, see [LaTeX/Mathematics](https://en.wikibooks.org/wiki/LaTeX/Mathematics) in Wikibooks.

#### Inline expressions

Inline-style expression can be written by surrounding the expression with dollar symbols (`$`).

```elixir
    iex(11)> as_ast("$x = 1$", math: true)
    {:ok, [{"p", [], [{"code", [{"class", "math-inline"}], ["x = 1"], %{line: 1}}], %{}}], []}
```

There must be no space between `$` and the surrounded expression. If you want to use a dollar sign in the same line as a math expression, you can escape the dollar with backslash (`\\$`).

#### Expressions as blocks

Display-style expression can be written by surrounding the expression with two dollar signs (`$$`).

```elixir
    iex(12)> as_ast("$$x = 1$$", math: true)
    {:ok, [{"p", [], [{"code", [{"class", "math-display"}], ["x = 1"], %{line: 1}}], %{}}], []}
```

### Github Flavored Markdown

GFM is supported by default, however as GFM is a moving target and all GFM extension do not make sense in a general context, EarmarkParser does not support all of it, here is a list of what is supported:

#### Strike Through

```elixir
    iex(13)> parsed("~~hello~~")
    [{"p", [], [{"del", [], ["hello"], %{}}], %{}}]
```

#### GFM Tables

Are not enabled by default

```elixir
    iex(14)> parsed("a|b\\n-|-\\nc|d\\n")
    [{"p", [], ["a|b\\n-|-\\nc|d\\n"], %{}}]
```

But can be enabled with `gfm_tables: true`

```elixir
    iex(15)> as_ast("a|b\n-|-\nc|d\n", gfm_tables: true)
    {:ok, [{
        "table",
        [],
        [
        {"thead", [], [{"tr", [], [{"th", [{"style", "text-align: left;"}], ["a"], %{}}, {"th", [{"style", "text-align: left;"}], ["b"], %{}}], %{}}], %{}},
        {"tbody", [], [{"tr", [], [{"td", [{"style", "text-align: left;"}], ["c"], %{}}, {"td", [{"style", "text-align: left;"}], ["d"], %{}}], %{}}], %{}}
        ],
        %{}
      }],
    []}
```

#### Syntax Highlighting

All backquoted or fenced code blocks with a language string are rendered with the given
language as a _class_ attribute of the _code_ tag.

For example:

```elixir
    iex(16)> [
    ...(16)>    "```elixir",
    ...(16)>    " @tag :hello",
    ...(16)>    "```"
    ...(16)> ] |> as_ast()
    {:ok, [{"pre", [], [{"code", [{"class", "elixir"}], [" @tag :hello"], %{}}], %{}}], []}
```

will be rendered as shown in the doctest above.

If you want to integrate with a syntax highlighter with different conventions you can add more classes by specifying prefixes that will be
put before the language string.

Prism.js for example needs a class `language-elixir`. In order to achieve that goal you can add `language-`
as a `code_class_prefix` to `EarmarkParser.Options`.

In the following example we want more than one additional class, so we add more prefixes.

```elixir
    iex(17)> [
    ...(17)>    "```elixir",
    ...(17)>    " @tag :hello",
    ...(17)>    "```"
    ...(17)> ] |> as_ast(%EarmarkParser.Options{code_class_prefix: "lang- language-"})
    {:ok, [{"pre", [], [{"code", [{"class", "elixir lang-elixir language-elixir"}], [" @tag :hello"], %{}}], %{}}], []}
```


#### Footnotes

**N.B.** Footnotes are disabled by default, use `as_ast(..., footnotes: true)` to enable them

Footnotes are now a **superset** of GFM Footnotes. This implies some changes

  - Footnote definitions (`[^footnote_id]`) must come at the end of your document (_GFM_)
  - Footnotes that are not referenced are not rendered anymore (_GFM_)
  - Footnote definitions can contain any markup with the exception of footnote definitions

        # iex(18)> markdown = [
        # ...(18)> "My reference[^to_footnote]",
        # ...(18)> "",
        # ...(18)> "[^1]: I am not rendered",
        # ...(18)> "[^to_footnote]: Important information"]
        # ...(18)> {:ok, ast, []} = as_ast(markdown, footnotes: true)
        # ...(18)> ast
        # [{"p", [], ["My reference",
        #       {"a",
        #         [{"href", "#fn:to_footnote"}, {"id", "fnref:to_footnote"}, {"class", "footnote"}, {"title", "see footnote"}],
        #       ["to_footnote"], %{}}
        #     ], %{}},
        #     {"div",
        #       [{"class", "footnotes"}],
        #       [{"hr", [], [], %{}},
        #       {"ol", [],
        #       [{"li", [{"id", "fn:to_footnote"}],
        #       [{"a", [{"title", "return to article"}, {"class", "reversefootnote"}, {"href", "#fnref:to_footnote"}], ["&#x21A9;"], %{verbatim: true}},
        #       {"p", [], ["Important information"], %{}}], %{}}
        # ], %{}}], %{}}]

  For more complex examples of footnotes, please refer to
  [these tests](https://github.com/RobertDober/earmark_parser/tree/master/test/acceptance/ast/footnotes/multiple_fn_test.exs)

#### Breaks

    Hard linebreaks are disabled by default

```elixir
    iex(19)> ["* a","  b", "c"]
    ...(19)> |> as_ast()
    {:ok,
    [{"ul", [], [{"li", [], ["a\nb\nc"], %{}}], %{}}],
    []}
```

    But can be enabled with `breaks: true`

```elixir
    iex(20)> ["* a","  b", "c"]
    ...(20)> |> as_ast(breaks: true)
    {:ok, [
      {"ul", [],
        [{"li", [], ["a", {"br", [], [], %{}}, "b", {"br", [], [], %{}}, "c"], %{}}],
      %{}}], []}
```

#### Enabling **all** options that are disabled by default

    Can be achieved with the `all: true` option

```elixir
    iex(21)> ["a^n^",
    ...(21)> "b~2~",
    ...(21)> "[[wikilink]]"]
    ...(21)> |> as_ast(all: true)
    {:ok, [{"p", [],
      ["a",
        {"sup", [], ["n"], %{}},
        {"br", [], [], %{}}, "b", {"sub", [], ["2"], %{}},
        {"br", [], [], %{}},
        {"a", [{"href", "wikilink"}], ["wikilink"], %{wikilink: true}}], %{}}],
    []}
```

#### Tables

Are supported as long as they are preceded by an empty line.

    State | Abbrev | Capital
    ----: | :----: | -------
    Texas | TX     | Austin
    Maine | ME     | Augusta

Tables may have leading and trailing vertical bars on each line

    | State | Abbrev | Capital |
    | ----: | :----: | ------- |
    | Texas | TX     | Austin  |
    | Maine | ME     | Augusta |

Tables need not have headers, in which case all column alignments
default to left.

    | Texas | TX     | Austin  |
    | Maine | ME     | Augusta |

Currently we assume there are always spaces around interior vertical unless
there are exterior bars.

However in order to be more GFM compatible the `gfm_tables: true` option
can be used to interpret only interior vertical bars as a table if a separation
line is given, therefore

     Language|Rating
     --------|------
     Elixir  | awesome

is a table (if and only if `gfm_tables: true`) while

     Language|Rating
     Elixir  | awesome

never is.

#### HTML Blocks

HTML is not parsed recursively or detected in all conditions right now, though GFM compliance
is a goal.

But for now the following holds:

A HTML Block defined by a tag starting a line and the same tag starting a different line is parsed
as one HTML AST node, marked with %{verbatim: true}

E.g.

```elixir
    iex(22)> lines = [ "<div><span>", "some</span><text>", "</div>more text" ]
    ...(22)> parsed(lines)
    [{"div", [], ["<span>", "some</span><text>"], %{verbatim: true}}, "more text"]
```

And a line starting with an opening tag and ending with the corresponding closing tag is parsed in similar
fashion

```elixir
    iex(23)> parsed(["<span class=\"superspan\">spaniel</span>"])
    [{"span", [{"class", "superspan"}], ["spaniel"], %{verbatim: true}}]
```

What is HTML?

We differ from strict GFM by allowing **all** tags not only HTML5 tags this holds for one liners....

```elixir
    iex(24)> parsed(["<stupid />", "<not>better</not>"])
    [{"stupid", [], [], %{verbatim: true}},
    {"not", [], ["better"], %{verbatim: true}}]
```

and for multi line blocks

```elixir
    iex(25)> parsed([ "<hello>", "world", "</hello>"])
    [{"hello", [], ["world"], %{verbatim: true}}]
```

#### HTML Comments

Are recognized if they start a line (after ws and are parsed until the next `-->` is found
all text after the next '-->' is ignored

E.g.

```elixir
    iex(26)> parsed(" <!-- Comment\ncomment line\ncomment --> text -->\nafter")
    [{:comment, [], [" Comment", "comment line", "comment "], %{comment: true}}, {"p", [], ["after"], %{}}]
```


#### Lists

Lists are pretty much GFM compliant, but some behaviors concerning the interpretation of the markdown inside a List Item's first
paragraph seem not worth to be interpreted, examples are blockquote in a tight [list item](ttps://babelmark.github.io/?text=*+aa%0A++%3E+Second)
which we can only have in a [loose one](https://babelmark.github.io/?text=*+aa%0A++%0A++%3E+Second)

Or a headline in a [tight list item](https://babelmark.github.io/?text=*+bb%0A++%23+Headline) which, again is only available in the
[loose version](https://babelmark.github.io/?text=*+bb%0A%0A++%23+Headline) in EarmarkParser.

furthermore [this example](https://babelmark.github.io/?text=*+aa%0A++%60%60%60%0ASecond%0A++%60%60%60) demonstrates how weird
and definitely not useful GFM's own interpretation can get.

Therefore we stick to a more predictable approach.

```elixir
    iex(27)> markdown = [
    ...(27)> "* aa",
    ...(27)> "  ```",
    ...(27)> "Second",
    ...(27)> "  ```" ]
    ...(27)> parsed(markdown)
    [{"ul", [], [{"li", [], ["aa", {"pre", [], [{"code", [], ["Second"], %{}}], %{}}], %{}}], %{}}]
```

Also we do support the immediate style of block content inside lists

```elixir
    iex(28)> parsed("* > Nota Bene!")
    [{"ul", [], [{"li", [], [{"blockquote", [], [{"p", [], ["Nota Bene!"], %{}}], %{}}], %{}}], %{}}]
```

or

```elixir
    iex(29)> parsed("1. # Breaking...")
    [{"ol", [], [{"li", [], [{"h1", [], ["Breaking..."], %{}}], %{}}], %{}}]
```


### Adding Attributes with the IAL extension

#### To block elements

HTML attributes can be added to any block-level element. We use
the Kramdown syntax: add the line `{:` _attrs_ `}` following the block.

```elixir
    iex(30)> parsed(["# Headline", "{:.from-next-line}"])
    [{"h1", [{"class", "from-next-line"}], ["Headline"], %{}}]
```

Headers can also have the IAL string at the end of the line

```elixir
    iex(31)> parsed(["# Headline{:.from-same-line}"])
    [{"h1", [{"class", "from-same-line"}], ["Headline"], %{}}]
```

A special use case is headers inside blockquotes which allow for some nifty styling in `ex_doc`*
see [this PR](https://github.com/elixir-lang/ex_doc/pull/1400) if you are interested in the technical
details

```elixir
    iex(32)> parsed(["> # Headline{:.warning}"])
    [{"blockquote", [], [{"h1", [{"class", "warning"}], ["Headline"], %{}}], %{}}]
```

This also works for headers inside lists

```elixir
    iex(33)> parsed(["- # Headline{:.warning}"])
    [{"ul", [], [{"li", [], [{"h1", [{"class", "warning"}], ["Headline"], %{}}], %{}}], %{}}]
```

It still works for inline code, as it did before

```elixir
    iex(34)> parsed("`Enum.map`{:lang=elixir}")
    [{"p", [], [{"code", [{"class", "inline"}, {"lang", "elixir"}], ["Enum.map"], %{line: 1}}], %{}}]
```


_attrs_ can be one or more of:

  * `.className`
  * `#id`
  * name=value, name="value", or name='value'

For example:

    # Warning
    {: .red}

    Do not turn off the engine
    if you are at altitude.
    {: .boxed #warning spellcheck="true"}

#### To links or images

It is possible to add IAL attributes to generated links or images in the following
format.

```elixir
    iex(35)> parsed("[link](url) {: .classy}")
    [{"p", [], [{"a", [{"class", "classy"}, {"href", "url"}], ["link"], %{}}], %{}}]
```

For both cases, malformed attributes are ignored and warnings are issued.

```elixir
    iex(36)> [ "Some text", "{:hello}" ] |> Enum.join("\n") |> as_ast()
    {:error, [{"p", [], ["Some text"], %{}}], [{:warning, 2,"Illegal attributes [\"hello\"] ignored in IAL"}]}
```

It is possible to escape the IAL in both forms if necessary

```elixir
    iex(37)> parsed("[link](url)\\{: .classy}")
    [{"p", [], [{"a", [{"href", "url"}], ["link"], %{}}, "{: .classy}"], %{}}]
```

This of course is not necessary in code blocks or text lines
containing an IAL-like string, as in the following example

```elixir
    iex(38)> parsed("hello {:world}")
    [{"p", [], ["hello {:world}"], %{}}]
```

## Limitations

  * Block-level HTML is correctly handled only if each HTML
    tag appears on its own line. So

        <div>
        <div>
        hello
        </div>
        </div>

    will work. However. the following won't

        <div>
        hello</div>

  * John Gruber's tests contain an ambiguity when it comes to
    lines that might be the start of a list inside paragraphs.

    One test says that

        This is the text
        * of a paragraph
        that I wrote

    is a single paragraph. The "*" is not significant. However, another
    test has

        *   A list item
            * an another

    and expects this to be a nested list. But, in reality, the second could just
    be the continuation of a paragraph.

    I've chosen always to use the second interpretation—a line that looks like
    a list item will always be a list item.

  * Rendering of block and inline elements.

    Block or void HTML elements that are at the absolute beginning of a line end
    the preceding paragraph.

    Thusly

        mypara
        <hr />

    Becomes

        <p>mypara</p>
        <hr />

    While

        mypara
         <hr />

    will be transformed into

        <p>mypara
         <hr /></p>

## Annotations

**N.B.** this is an experimental feature from v1.4.16-pre on and might change or be removed again

The idea is that each markdown line can be annotated, as such annotations change the semantics of Markdown
they have to be enabled with the `annotations` option.

If the `annotations` option is set to a string (only one string is supported right now, but a list might
be implemented later on, hence the name), the last occurrence of that string in a line and all text following
it will be added to the line as an annotation.

Depending on how that line will eventually be parsed, this annotation will be added to the meta map (the 4th element
in an AST quadruple) with the key `:annotation`

In the current version the annotation will only be applied to verbatim HTML tags and paragraphs

Let us show some examples now:

### Annotated Paragraphs

```elixir
    iex(39)> as_ast("hello %> annotated", annotations: "%>")
    {:ok, [{"p", [], ["hello "], %{annotation: "%> annotated"}}], []}
```

If we annotate more than one line in a para the first annotation takes precedence

```elixir
    iex(40)> as_ast("hello %> annotated\nworld %> discarded", annotations: "%>")
    {:ok, [{"p", [], ["hello \nworld "], %{annotation: "%> annotated"}}], []}
```

### Annotated HTML elements

In one line

```elixir
    iex(41)> as_ast("<span>One Line</span> // a span", annotations: "//")
    {:ok, [{"span", [], ["One Line"], %{annotation: "// a span", verbatim: true}}], []}
```

or block elements

```elixir
    iex(42)> [
    ...(42)> "<div> : annotation",
    ...(42)> "  <span>text</span>",
    ...(42)> "</div> : discarded"
    ...(42)> ] |> as_ast(annotations: " : ")
    {:ok, [{"div", [], ["  <span>text</span>"], %{annotation: " : annotation", verbatim: true}}], []}
```

### Commenting your Markdown

Although many markdown elements do not support annotations yet, they can be used to comment your markdown, w/o cluttering
the generated AST with comments

```elixir
    iex(43)> [
    ...(43)> "# Headline --> first line",
    ...(43)> "- item1 --> a list item",
    ...(43)> "- item2 --> another list item",
    ...(43)> "",
    ...(43)> "<http://somewhere/to/go> --> do not go there"
    ...(43)> ] |> as_ast(annotations: "-->")
    {:ok, [
        {"h1", [], ["Headline"], %{}},
        {"ul", [], [{"li", [], ["item1 "], %{}}, {"li", [], ["item2 "], %{}}], %{}},
        {"p", [], [{"a", [{"href", "http://somewhere/to/go"}], ["http://somewhere/to/go"], %{}}, " "],
          %{annotation: "--> do not go there"}}],
      []}
```


### EarmarkParser.as_ast/2

    iex(44)> markdown = "My `code` is **best**"
    ...(44)> {:ok, ast, []} = EarmarkParser.as_ast(markdown)
    ...(44)> ast
    [{"p", [], ["My ", {"code", [{"class", "inline"}], ["code"], %{line: 1}}, " is ", {"strong", [], ["best"], %{}}], %{}}]



```elixir
    iex(45)> markdown = "```elixir\nIO.puts 42\n```"
    ...(45)> {:ok, ast, []} = EarmarkParser.as_ast(markdown, code_class_prefix: "lang-")
    ...(45)> ast
    [{"pre", [], [{"code", [{"class", "elixir lang-elixir"}], ["IO.puts 42"], %{}}], %{}}]
```

**Rationale**:

The AST is exposed in the spirit of [Floki's](https://hex.pm/packages/floki).

### EarmarkParser.version/0

  Accesses current hex version of the `EarmarkParser` application. Convenience for
  `iex` usage.



## Contributing

Pull Requests are happily accepted. But you need to certify that the submitted code **does not contain any parts generated by AI**.

### mix format

Now we have decided to enforce formatting, when providing PRs please be sure that that `mix format --check-formatted` passes
because it will be tested in the GHA workflow

### Editing README

Please be aware of one _caveat_ when correcting/improving `README.md`.

The `README.md` is generated by the coammand mix task `xtra` from `README.md.eex` and
docstrings by means of `%moduledoc` or `%functiondoc` directives.

Please identify the origin of the generated text you want to correct and then
apply your changes there.

Then issue the mix task `readme`, this is important to have a correctly updated `README.md` after the merge of your PR.

Thank you all who have already helped with Earmark/EarmarkParser, your names are duely noted in [RELEASE.md](RELEASE.md).

## Author

Copyright © 2014,5,6,7,8,9;2020 Dave Thomas, The Pragmatic Programmers
@/+pragdave,  dave@pragprog.com
Copyright © 2020,1,2,3,4,5,6,7 Robert Dober
robert.dober@gmail.com

## LICENSE

Same as Elixir, which is Apache License v2.0. Please refer to [LICENSE](LICENSE) for details.

<!-- SPDX-License-Identifier: Apache-2.0 -->
