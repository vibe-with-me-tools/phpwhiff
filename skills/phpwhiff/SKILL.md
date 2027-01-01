---
name: phpwhiff
description: Check and fix PHP code style with phpwhiff, a fast rewrite of PHP_CodeSniffer that reads the project's phpcs.xml. Use after creating or editing PHP files, when asked to fix phpcs, PSR-12 or WordPress coding standard problems, or when a phpcs check fails in CI.
---

# phpwhiff

phpwhiff gives the messages of `phpcs` and the fixes of `phpcbf`, and checks most whole projects in under a second.
So check each file after you edit it, and the whole project before you say you are done.

## Before the first check

1. Run `phpwhiff --version`. If it is missing, ask before you install it. The install command is in the
   [README](https://github.com/vibe-with-me-tools/phpwhiff#try-it). If the answer is no, use the project's own `phpcs`.
2. Look for `.phpcs.xml`, `phpcs.xml`, `.phpcs.xml.dist` or `phpcs.xml.dist`, and run phpwhiff from that folder.
   It then needs no `--standard`.
3. If there is no such file, look for the standard in `composer.json` and the CI files, and pass it, as in
   `--standard=WordPress`. If nothing names one, ask. Without a standard phpwhiff uses PSR-12, which is wrong for
   most WordPress code.

## After each edit

Check only the files you changed:

```sh
phpwhiff -q -s --report=emacs path/to/file.php
```

Each line is `path:line:column: type - message (rule)`. Then:

1. Fix what your edit caused. Leave older problems alone unless you were asked to clean up, and mention them instead.
2. Fix layout by hand if it is a line or two. For more, use `--fix` as described below.
3. Check again until your own changes are clean.

## Before you finish

If the project has a `phpcs.xml` that names its folders, check all of it, as its build server would:

```sh
phpwhiff -q --report=summary
```

Otherwise name the folders. Report what is left, and say which of it was there before you started.

## Fixing

```sh
phpwhiff -q --fix path/to/file.php
```

- It rewrites the **whole file**, not only your lines. In a file with many old problems that makes a large diff, so
  ask first.
- Name files. Don't run it on a folder unless you were asked to.
- Read the file again before you edit it further, because it has changed.

## Exit codes

They mean different things when checking and when fixing. **`--fix` exits with 1 when it worked.**

| Code | Checking | With `--fix` |
|---|---|---|
| 0 | clean | nothing to fix |
| 1 | problems, none of them fixable by `--fix` | everything fixable was fixed |
| 2 | problems, and `--fix` can fix some | some files could not be fixed |
| 3 | the run failed, **nothing was checked** | the run failed |

After `--fix`, check again: problems that need judgement are still there.

## Don't

- **Don't silence a message to get a clean result.** No `phpcs:ignore`, no `--exclude` and no change to `phpcs.xml`
  unless the user agrees.
- **Don't treat `WordPress.Security` and `WordPress.DB` messages as style.** They can be real holes. Escape for the
  place the value is printed (`esc_html`, `esc_attr`, `esc_url`), unslash and sanitize input, verify the nonce, and
  use `$wpdb->prepare()`. Read the code first: wrapping a value in the wrong function quiets the message and leaves
  the bug.
- **Don't call exit code 3 clean.** If phpwhiff lacks rules that the standard needs, it names them and stops. Use the
  project's `phpcs`, or run with `--partial` and say which rules were not checked.
- **Don't call a clean result correct code.** phpwhiff checks style and some security patterns. Run the tests too.
