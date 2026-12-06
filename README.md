# nvim-config

Neovim config for Java/Spring Boot (Gradle, multiple JDKs) and Angular, built for Swedish QWERTY on a ZSA Moonlander.

Requires Neovim 0.12+, git, a C compiler and Java 21+ (to run jdtls).

```sh
git clone https://github.com/demonboat/nvim-config ~/.config/nvim
```

The first start installs plugins via `vim.pack`, then language servers and tools via Mason, and finally treesitter parsers. Restart once Mason is done (`:Mason` shows status).

## Layout

One file per feature, loaded in order from `init.lua`. Removing a feature means deleting its `require` line and its file.

| File | Does |
|---|---|
| `lua/config/options.lua` | Editor options |
| `lua/config/keymaps.lua` | General keys, including ö/ä/å |
| `lua/config/plugins.lua` | Every plugin, in one list |
| `lua/config/mason.lua` | Language servers and tools to install |
| `lua/config/theme.lua` | Theme and light/dark toggle |
| `lua/config/treesitter.lua` | Parsers and highlighting |
| `lua/config/lsp.lua` | Language servers, completion, LSP keys |
| `lua/config/imports.lua` | `:FixImports` |
| `lua/config/hover.lua` | Hover docs under the mouse, optionally under the cursor |
| `lua/config/java.lua` + `ftplugin/java.lua` | jdtls, JDK discovery, Java keys |
| `lua/config/spring.lua` | Spring Boot |
| `lua/config/git.lua` | Sign column changes and diff views |
| `lua/config/picker.lua` | Find files, text, symbols |
| `lua/config/explorer.lua` | File explorer |
| `lua/config/claude.lua` | Claude Code |
| `lua/config/dap.lua` | Debugging |
| `lua/config/format.lua` | Formatting |
| `lua/config/gradle.lua` | `:Gradle` and Gradle keys |
| `lua/config/checkstyle.lua` | Checkstyle diagnostics |
| `lua/config/statusline.lua` | Statusline |
| `lua/config/clue.lua` | Key hints, loaded last |

Common changes:

- New plugin: add it to `plugins.lua`, configure it in its own file, `require` that file in `init.lua`.
- New language server: add the Mason package to `mason.lua` and the server name to `vim.lsp.enable` in `lsp.lua`.
- New key: put it in the file of the feature it belongs to, with a `desc` so it shows up in the key hints.

## Keeping it working

Plugin versions are pinned in `nvim-pack-lock.json`, so a fresh install gets exactly the same code. Nothing updates by itself. Update on purpose with `:lua vim.pack.update()`, try it, and commit the lockfile if it works. If an update breaks something, `git checkout nvim-pack-lock.json` and restart.

Everything else uses Neovim's built-in APIs (`vim.pack`, `vim.lsp.config`, `vim.lsp.enable`, `vim.lsp.completion`) rather than plugin frameworks.

## Speed

Heavy parts load only when used: the picker, file explorer, debugger and Claude on their first key press, jdtls and Spring Boot after a Java file is shown, and Mason's install check after startup. Treesitter is used for highlighting, and regex syntax only loads for filetypes without a parser.

Measure with:

```sh
scripts/bench.sh              # empty start
scripts/bench.sh Foo.java 20  # opening a file, 20 runs
```

It prints the median startup time and the slowest steps. For reference: about 18 ms for an empty start and 30 ms for a Java file, against about 5 ms for `nvim --clean`.

## Plugins

| Plugin | Why |
|---|---|
| mason.nvim | Installs language servers and tools |
| nvim-lspconfig | Ready-made server configs, used through `vim.lsp.enable` |
| nvim-jdtls | jdtls needs more than plain LSP |
| nvim-dap | Debugging and tests |
| nvim-treesitter | Installs parsers |
| mini.pick | Find files and text |
| mini.files | File explorer |
| mini.extra | LSP symbols, references and diagnostics in the picker |
| mini.diff | Git changes in the sign column |
| mini.clue | Shows which keys can follow, e.g. after Space |
| spring-boot.nvim | Spring Boot: completion in application.yml/.properties, beans and endpoints |
| codediff.nvim | VSCode-style diffs, colors follow the theme |
| claudecode.nvim | Claude Code in Neovim: sees selections and open files, shows edits as diffs |
| nightfox.nvim | Theme: dayfox (light) and nightfox (dark), toggle with `<leader>ut` |

In the diff view: `öc`/`äc` previous/next change, `öf`/`äf` previous/next file, `-` stage/unstage, `t` side-by-side or inline, `q` close, `g?` all keys.

In the file explorer: `j`/`k` up/down, `l` enter directory, `Enter` open file and close, `h` go up a level, `q` close. Create, rename and delete by editing the lines as text, then save with `=`. `g?` shows all keys.

Update with `:lua vim.pack.update()`.

## Java

JDKs are found automatically in SDKMAN, mise, asdf, `~/.jdks`, `/usr/lib/jvm` and macOS JavaVirtualMachines, and passed to jdtls as runtimes. `JAVA_HOME` becomes the default if set. Gradle toolchains handle the rest.

Formatting uses `java-style/eclipse-formatter.xml` (profile `m3-java-formatter`).

Checkstyle runs when a Java file is opened or saved and shows up as diagnostics. The project's `config/checkstyle/checkstyle.xml` is used if it exists, otherwise `java-style/checkstyle.xml`.

The Spring Boot server only starts in projects that have Spring Boot in the build.

Debugging a Spring Boot app: `./gradlew bootRun --debug-jvm`, then `<leader>dc` and pick Attach. `<leader>dc` also lists main classes that can be launched directly.

## Statusline

Custom, in `lua/config/statusline.lua`: mode, file, git branch and changed lines on the left; LSP progress, diagnostics, language servers, filetype and position on the right.

## Keys

Leader is Space. Stock Vim is untouched.

| Key | Does |
|---|---|
| `ö` / `ä` | `[` / `]`, e.g. `öd` `äd` diagnostics, `öq` `äq` quickfix |
| `Ö` / `Ä` | `{` / `}` |
| `å` / `Å` | `` ` `` / `^` |
| `-` / `<leader>-` | File explorer at current file / at project root |
| `<leader>f` `/` `b` `h` `r` | Files, search, buffers, help, resume last search |
| `<leader>s` `o` `R` | Project symbols, file symbols, references |
| `gd` `gD` | Definition, declaration |
| Mouse | Rest on a symbol for hover docs, like IntelliJ and VS Code |
| `K` `grn` `gra` `grr` `gri` `gO` | Built in: hover, rename, code action, references, implementation, symbols |
| `<leader>cf` | Format (prettier for web files, otherwise LSP) |
| `<leader>ci` | Fix imports: add missing, remove unused (also `:FixImports`) |
| `<leader>e` `<leader>x` | Diagnostic under cursor, project diagnostics |
| `<leader>jv` `jc` `jm` | Extract variable/constant/method |
| `<leader>jt` `jn` | Test class, test nearest method |
| `<leader>db` `dc` `do` `di` `du` | Breakpoint, start/continue, step over/into/out |
| `<leader>dk` `ds` `dr` `dq` | Value, scopes, REPL, terminate |
| `<leader>vv` `vs` `vm` | Diff: changes, staged, vs main (`:CodeDiff <rev>` for anything else) |
| `öh` `äh` / `gh` `gH` | Previous/next hunk / stage, reset hunk (`gh` also works as a textobject) |
| `<leader>vo` | Show changes inline |
| `<leader>vh` | File history, or history of selected lines in visual mode |
| `<leader>ac` `af` | Toggle Claude, focus Claude |
| `<leader>ar` `aC` | Resume session, continue last session |
| `<leader>ab` / `<leader>as` | Add file / send selection (in the file explorer: add file) |
| `<leader>aa` `ad` | Accept/reject Claude's change |
| `<leader>gr` `gb` `gt` | Gradle bootRun, build, test (`:Gradle <task>` for the rest) |
| `<leader>ut` | Toggle light/dark theme |
| `<leader>uh` | Toggle hover docs when the cursor rests (off by default) |

## Moonlander

Oryx changes this config is designed around, smallest first:

1. Layer 1: `KC_BSLS` becomes `SE_BSLS` (otherwise it types `'`), and `4` goes on the J position.
2. Right thumb: Tab becomes `MO(1)`. J and K become plain `KC_J`/`KC_K` so they can be held down.
3. Left edge, Q row (empty today): Esc, optionally `LCTL_T(KC_ESC)`.
4. Later: Mac mode as its own layer instead of the J/K split.
