<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/banner-dark.svg">
    <img src="assets/banner-light.svg" alt="phpwhiff, the bloody fast PHP sniffer: a red-eared bloodhound running with its nose to the code" width="100%">
  </picture>
</p>

<p align="center">
  <a href="#try-it">Try it</a> ·
  <a href="#is-it-really-the-same">Is it really the same?</a> ·
  <a href="#teach-your-coding-agent-to-sniff">For coding agents</a> ·
  <a href="#what-it-cant-do-yet">What it can't do yet</a> ·
  <a href="docs/in-your-project.md">In your project</a> ·
  <a href="docs/benchmarks.md">All the timings</a>
</p>

**phpwhiff sniffs out PHP code style problems before `phpcs` has got its shoes on.** It is
[PHP_CodeSniffer](https://github.com/PHPCSStandards/PHP_CodeSniffer) written again in
[Blood](https://github.com/anomalyco/blood): one small program that reads your `phpcs.xml`, knows PSR-12 and the
WordPress standards by heart, and gives the same messages.

![A race at true speed. 188 WooCommerce files with the WordPress standard: phpcs takes 9.85 seconds on one core and 2.70 on four, phpwhiff 0.10. All three find 643 errors and 394 warnings.](assets/demo.gif)

## Try it

phpwhiff runs on Linux, and on a [Mac with Apple silicon](#on-a-mac). This puts one program into `~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/vibe-with-me-tools/phpwhiff/main/install.sh | sh
```

As a GitHub Action, it can check every pull request and put its notes beside the code:

```yaml
- uses: actions/checkout@v7
- uses: vibe-with-me-tools/phpwhiff@v0.3.0
  with:
    args: --standard=WordPress .
```

Or build it yourself, with the [Blood](https://blood-lang.org) compiler and Clang 16 or newer. It takes seconds:

```sh
git clone https://github.com/vibe-with-me-tools/phpwhiff && cd phpwhiff
blood build . -o phpwhiff
```

Then use it as you use `phpcs`:

```sh
phpwhiff                                 # the rules and folders of your phpcs.xml
phpwhiff --standard=PSR12 src tests      # a standard and folders
phpwhiff --standard=WordPress my-plugin  # nothing else to install
phpwhiff -n --report=summary src         # errors only, one line for each file
phpwhiff --report=checkstyle src         # for a build server; also junit, json, csv, emacs
phpwhiff --fix src                       # fix what can be fixed, as phpcbf does
```

`phpwhiff --help` has all the options. [In your project](docs/in-your-project.md) has a commit hook and more.

## How bloody fast?

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/speed-dark.svg">
  <img src="assets/speed-light.svg" alt="Seconds to check a project. WooCommerce src, 1,732 files, WordPress standard: phpcs 70.1, phpcs on four cores 20.1, phpwhiff 0.36. Laravel src, 1,767 files, PSR-12: phpcs 11.0, on four cores 2.92, phpwhiff 0.06." width="100%">
</picture>
</p>

`phpcs` uses one core unless you pass `--parallel`, so the fair race is the middle bar: phpwhiff is about 50
times faster there. These are times on one Linux machine with four cores. [All the timings](docs/benchmarks.md) include
smaller jobs, where the gap is smaller too, and `phpcs` with its cache, which is close. `tools/bench.py` times your own
project.

## Is it really the same?

A fast tool that smells different things is no use. So a script ran both programs on the same real files and compared
every message: its line, column, rule, type, severity and text, and whether `phpcbf` can fix it.

| Standard | Real files | Messages | Files with the same result |
|---|---|---|---|
| WordPress | 31,034 | 6.55 million | 31,019 |
| PSR-12 | 32,252 | 4.07 million | 32,247 |

On the other 15 files in the WordPress row, PHP_CodeSniffer itself stops with a PHP error. The five in the PSR-12 row
are explained in [the full comparison](docs/comparison.md), along with broken code, reports, options and the few
differences you may notice. To see for yourself:

```sh
python3 tools/compare.py --phpcs vendor/squizlabs/php_codesniffer --whiff ./phpwhiff path/to/code
```

## Does it fix, too?

Yes. `phpwhiff --fix` does the work of `phpcbf`: every rule of PSR-1, PSR-2, PSR-12 and the WordPress standards that
`phpcbf` can fix, phpwhiff can fix as well. It changes your files in place, so commit first, or add `--suffix=.fixed`
to get the fixed code in files beside them.

A script had both programs fix the same real files and compared the results, byte for byte:

| Standard | Real files | Files that needed fixing | Files that came out the same |
|---|---|---|---|
| WordPress | 19,356 | 14,154 | 14,131 |
| PSR-12 | 19,356 | 11,507 | 11,506 |

On 12 of the 23 other WordPress files `phpcbf` stops with a PHP error of its own. Four neither program can finish. The
last seven are real Laravel and Symfony files that `phpcbf` turns into broken PHP, and there phpwhiff differs on purpose.
PHP then compiled every fixed file, and none was broken by it: [how that was checked](docs/comparison.md#fixing).

It is quick at this too. Fixing the 188 WooCommerce files above with the WordPress standard took `phpcbf` 35 seconds on
one core and 12 on four, and phpwhiff 0.32.

What it can't fix, it leaves alone and reports, as `phpcbf` does. A file with the marks of an unfinished Git merge is
not touched at all.

## Teach your coding agent to sniff

Coding agents write a lot of PHP, and often find out on the build server that it has the wrong style. phpwhiff is quick
enough for an agent to check the **whole project** before it says "done": 0.36 seconds for the 1,732 files of WooCommerce
above, where `phpcs` needs 20 on four cores. It is one program, so there is nothing to set up with Composer first.

This adds a [skill](skills/phpwhiff/SKILL.md) to your project, for Claude Code and other agents that read skills:

```sh
npx skills add vibe-with-me-tools/phpwhiff
```

It tells the agent to check what it edits, to fix what it broke and leave your old code alone, and not to quiet a message
with `phpcs:ignore` unless you agree.

A skill is advice, and an agent can forget it. In Claude Code, a hook runs every time. This one checks each PHP file
after an edit and shows Claude the errors. It never changes a file, stays silent in projects without a `phpcs.xml`, and
needs `jq`. Put it into `.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "${CLAUDE_PROJECT_DIR}/.claude/skills/phpwhiff/scripts/check-edited-php.sh",
            "args": []
          }
        ]
      }
    ]
  }
}
```

## What it can't do yet

- **Other standards:** PSR-1, PSR-2, PSR-12, WordPress, WordPress-Core, WordPress-Extra and WordPress-Docs are
  complete. The Squiz, PEAR and Zend standards, PHPCompatibility, WooCommerce's own standard and VIP need rules
  that aren't here. phpwhiff then stops and names them, so that a clean result never means "not looked at".
  With `--partial` it runs the rules it has.
- **The syntax check needs PHP:** the WordPress standard includes `Generic.PHP.Syntax`, which asks PHP itself. If
  there is no `php`, phpwhiff says so and runs everything else.
- **Names of PHP's own functions:** some WordPress rules need them. phpwhiff has those of PHP 8.3 built in, while
  PHP_CodeSniffer asks the PHP it runs on.
- **Rules written in PHP:** your own sniff classes can't run, because there is no PHP inside.
- **JavaScript and CSS files:** skipped. PHP_CodeSniffer 3 looks at them. Version 4 no longer does.
- **Less used options:** `--filter`, `--bootstrap`, `-a`, and the diff, blame, info and code reports.
- **Encodings:** UTF-8 only.

## On a Mac

You need Apple silicon and macOS 15 or newer, and to build it yourself also Apple's command line tools
(`xcode-select --install`). GitHub [builds and tests phpwhiff on a Mac](../../actions/workflows/ci.yml), and no release
is made unless that passes. The big comparison and all the timings here were made on Linux, so how fast it is on your
Mac is still an open question: `tools/bench.py` answers it.

## Questions people ask

**Why Blood?** It compiles to a small native program, runs work on all cores with one call, and comes with a regular
expression library that understands PHP's patterns. It is also early pre-alpha, by its own words. phpwhiff pins the
compiler version it was tested with, and never changes your code unless you say `--fix`.

**Why not just use Mago?** [Mago](https://github.com/carthage-software/mago) is a fine and much bigger toolchain, with
its own rules and its own settings file. phpwhiff is for projects that already have a `phpcs.xml` and want the same
answers, sooner.

**Was it written by AI?** Yes. An AI coding agent, Claude, wrote the code at the request of the owner of this repository. That
is why the comparison above exists: you don't have to trust the author, only the check, and you can run it yourself.

**Is there a `phpcbf`?** It is built in: `phpwhiff --fix`. A script that calls `phpcbf` can call that instead, with the
same options and exit codes.

## Contributing

The most useful thing you can send is a PHP file where phpwhiff and `phpcs` disagree. [How it is
made](docs/how-it-is-made.md) shows where things are.

## Credit and licence

All the nose, none of the credit: the rules, their names and messages, and the reports are the work of others. If
phpwhiff is useful to you, so is their work, and PHP_CodeSniffer takes
[donations](https://opencollective.com/php_codesniffer).

- [PHP_CodeSniffer](https://github.com/PHPCSStandards/PHP_CodeSniffer), by Greg Sherwood, Squiz, Juliette Reinders
  Folmer and many contributors. BSD 3-Clause.
- [WordPress Coding Standards](https://github.com/WordPress/WordPress-Coding-Standards), by John Godley and
  contributors. MIT.
- [PHPCSExtra](https://github.com/PHPCSStandards/PHPCSExtra) and
  [PHPCSUtils](https://github.com/PHPCSStandards/PHPCSUtils), by their contributors. LGPL 3.0 or later. This covers
  `extra.blood`, `utils.blood` and `arraykey.blood` in `src`.

phpwhiff is a rewrite of parts of them, and is not made or endorsed by any of them. The rest is under the BSD
3-Clause licence. See `LICENSE` and the folder `licenses`.
