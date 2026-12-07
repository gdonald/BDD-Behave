# Changelog

## v0.9.6 - 2026-12-07

### Added

- `needs-whole-files` on the `BDD::Behave::Formatter` role. Under `--parallel`
  the parent hands a formatter each worker's events one whole file at a time,
  unless the formatter returns `False`, as `progress` does
- A location can name one of several examples registered at the same line, as
  `FILE:LINE[N]` for the Nth. `--only-example`, `.behave-failures`, and
  `--bisect` use it, so rerunning a failure from a loop runs only that example
- The `--list-examples-format=json` tree gives each group and example `occurrence`
  and `shares-line`
- A `lib` setting in `.behave` for include paths, as
  `configure-behave -> $c { $c.lib('lib', 'specs/lib') }`. With no setting,
  `lib` is used
- `--compile-modules=FILE` loads each module listed under `provides` in the
  META6.json FILE, writing its precompilation, and exits
- Under `--parallel`, the modules listed under `provides` in `META6.json` are
  precompiled before the spec files, reported as one timed line
- The precompile and discovery passes print each spec file numbered and timed
  as it loads. A pass that times out names the file it was loading and the one
  loaded before it
- A spec file that fails to load from an inconsistent precompilation cache
  (`New type Stash for ... is not a mixin type`) has the cache rebuilt, and
  every spec file is discovered again

### Changed

- `bin/behave` no longer adds `lib` to the include path itself. The paths come
  from the `lib` setting. Workers, the coverage child process, and watch runs
  get the parent's include paths in the same order
- A `before-all`, `before-each`, or `after-each` hook that throws fails the
  example instead of printing a warning. A failing `before-each` skips the
  example body, and a failing `before-all` fails every example in its group.
  Hook failures are reported without a source location line
- One-liner examples are named by their matcher in formatter output and in the
  failure list. The `example-auto-description` method on the
  `BDD::Behave::Formatter` role is removed
- Coverage leaves `elsif` lines, pair lines in a hash or argument list,
  `CATCH` and `CONTROL` openers, and branches on continuation lines out of the
  executable lines, since MoarVM reports no hits for them

### Fixed

- Expectation, `is-expected`, `aggregate-failures`, and mock call locations
  pointed at behave's own precompiled source (`site#sources/<sha1>`) when
  BDD::Behave was installed rather than loaded from `lib/`. They now point at
  the spec file and line
- Under `--parallel`, the `tap`, `json`, `junit`, `html`, `documentation`, and
  `tree` formatters could report an example under a group from another file
  that a different worker was running at the same time
- Under `--parallel`, examples registered in a loop at one line were all
  reported under the first example's description, failures included. Top-level
  examples registered in a loop also ran more than once
- Specs failed to load on Rakudo builds that compile with the RakuAST frontend
  (`Incompatible MROs in P6opaque rebless`). Under that frontend, groups and
  examples whose block spans several lines also reported the line after the one
  they were declared on
- Configured hooks did not run under `--parallel`, since workers did not load
  the parent's config files
- The report for a failing expectation on a finite list did not show the
  list's values
- `BEHAVE_DISABLE_CONFIG` was passed on to processes that specs start

## v0.9.5 — 2026-08-28

### Added

- The coverage report is built by CI and published to
  [https://coverage.behave.dev](https://coverage.behave.dev)

### Changed

- An omitted `--parallel` now defaults to the CPU core count. A selection that
  resolves to a single spec file still runs in this process with no workers,
  since reaching the parallel runner costs a precompile subprocess, a discovery
  subprocess, and a worker subprocess. Pass `--parallel 1` to put one file
  through a worker anyway. Under `--coverage` the omitted default stays at the
  core count for any file count
- The precompile pass is skipped for a selection of one spec file, and when
  discovery runs in this process. Nothing loads the spec files concurrently in
  either case, which is the only thing the pass protects against
- The default `--parallel-mode` and the set of modes it accepts come from
  `BDD::Behave::Configuration` rather than from a literal in `bin/behave`
- The ancestry walk of a spec node is cached, and the repeated work on the
  per-example path is cut, so a large suite spends less time between examples
- JSON events are emitted with less work per event
- A worker's output is collected without re-slicing the buffer after every
  line, and its events are parsed without scanning character by character
- Coverage log lines are parsed without regexes, and each file's covered-line
  set is computed once rather than on every read

### Fixed

- An expectation failure carrying no message of its own reached the JSON event
  stream and the parallel parent with an empty `message`. Both now render the
  same `Expected: ... / to be: ...` text the serial runner shows

### Removed

- The bundled `docs-src/` manual. The documentation is at
  [https://behave.dev/docs](https://behave.dev/docs)
- Three unreachable code paths: the read-only `STORE` on a `let` declared
  inside a running example, which the sub's return decontainerized before any
  caller could assign to it, and the basename comparison in location matching
  in `DryRun` and `Parallel`, which the path-suffix comparison above it already
  answered

## v0.9.4 — 2026-07-15

### Added

- A precompile pass before parallel discovery, building every spec file's module
  precompilation in one `--compile-only` subprocess so a single process writes
  the whole dependency graph and discovery and the workers only read it
- Recovery from a cache left inconsistent by earlier runs: a precompile pass
  that dies clears the project's reported `.precomp` directories and rebuilds
- `--no-precompile` to skip the precompile pass
- `--compile-only` to load the given spec files, writing their precompilation,
  and exit without running examples or printing

### Fixed

- A worker or the discovery subprocess killed by a signal such as SIGSEGV no
  longer reads as exit 0 and "0 examples" success. Signal deaths fold to the
  128+N convention across the lpt, queue, isolated, and serial worker paths and
  fail the run with a message naming the signal

## v0.9.3 — 2026-07-10

### Fixed

- Parallel discovery no longer hangs when a spec file fails to load in a worker
- Failure reasons now reach the JSON formatter, so parallel runs report full
  failure detail instead of an empty failure record
- JSON event attributes emit in a stable order
- Stray non-object lines in a worker's JSON stream are no longer treated as
  valid events
- Temporary paths are created before workers write to them
- Mocked time no longer drifts backward between reads

## v0.9.2 — 2026-06-24

### Added

- Live coverage progress line when filtering the raw log on a terminal, with a
  percent, a bar, and a rough ETA
- Fallback content on a coverage HTML file page when the source is unavailable

### Changed

- Coverage now defaults to the lighter `MVM_COVERAGE_CONTROL=0` line-hit mode;
  pass `--coverage-counts` for the heavier per-line execution counts

### Fixed

- Environment variable propagation to parallel workers

## v0.9.1 — 2026-06-01

### Added

- Bareword slang for `let`, so blocks can reference fixtures as `owner` in
  addition to `:owner`
- `raise` and `throw` aliases for the `raise-error` exception matcher
- `--version` flag on the `behave` CLI

### Removed

- Per-example memory profiling.

### Fixed

- Parallel worker distribution and a `require` failure under `--parallel`
- Line number rendering in spec failure output

## v0.9.0 — 2026-05-25

Spec-tree runner with hooks, mocks, custom matchers, and parallel execution.

### Added

- **Documentation**
  - mkdocs site under `docs-src/`, published to the `gh-pages` branch at <https://gdonald.github.io/BDD-Behave/>
  - Spec-driven doc extraction
- **Core DSL**
  - `describe` / `it` / `specify` with arbitrary nesting on a spec tree
  - `before` / `after` / `around` hooks, including metadata-keyed and inherited variants
  - `let` / `let!` (eager) / `subject` / `is-expected` one-liner syntax
  - Shared contexts and shared examples
  - Tags, focus, and skip
  - Example filtering by name or metadata
  - Pending examples, dry-run, and example listing
  - Run by file, directory, line number, or a single block
- **Expectations**
  - Custom and composable matcher DSL
  - Matchers for equality, comparison, `be-between` / `be-within`, boolean, nil, type checking, `respond-to`, `have-attributes`, `include`, `all`, sequence, `match`, string content, `change` / `change-by` / `change-from-to`, junctions, exceptions (`raise-error` with attribute matching), promises, supplies/channels, and `eventually` for async
  - `aggregate_failures` block plus auto-aggregation
- **Mocks**
  - Doubles, method stubbing, spies with call verification, and partial mocking
- **Runner & CLI**
  - Parallel execution with queue distribution, a discovery subprocess, per-shard retry on worker crash, and aggregated memory / profile / benchmark output
  - `--fail-fast`, `--watch`, `--progress-total`, retry, seed control, and bisect for flaky specs
  - Code coverage metrics, compatible with `--parallel`
- **Formatters**
  - Progress (default), TAP, JUnit, JSON, JsonEvents, HTML, Tree, and Documentation
- **Diagnostics**
  - Junction-aware, shape-detecting diffs
  - Timing profiling, memory profiling, and benchmarking with baselines
  - Time mocking
- **Configuration**
  - File-based configuration with CLI precedence

### Changed

- Migrated files from Perl 6 file extensions to Raku throughout
- Reworked expectations to accept actual values
- Replaced the grammar-driven core with an in-memory spec tree (`Suite` → `ExampleGroup` → `Example` / `Hook`) walked by the runner
- Regrouped `lib/`, `t/`, and `specs/` by feature area (`core/`, `expectations/`, `parallel/`, etc.)
- Default formatter is now Progress

## v0.0.3 — 2019-09-14

Grammar-driven runner with a small DSL.

### Added

- `describe` / `context` / `it` blocks with nesting
- `let(:name) => { ... }` with block-scoped overrides
- `expect(x).to.be(y)` equality matcher, with `.to.not` for negation
- Variable interpolation in expectations (`expect(:foo).to.be(42)`, `expect(42).to.be(:foo)`)
- CLI `behave [path]` runner; auto-discovers `specs/*spec.p6` when no path is given
- Colorized output and failure reporting with file and line numbers
