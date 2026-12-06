# nvim-config

Neovim-config för Java/Spring Boot (Gradle, flera JDK:er) och Angular, byggd för svenskt QWERTY på en ZSA Moonlander.

Kräver Neovim 0.12+, git, en C-kompilator och Java 21+ (för att köra jdtls).

```sh
git clone https://github.com/demonboat/nvim-config ~/.config/nvim
```

Första starten installerar plugins via `vim.pack`, sedan språkservrar och verktyg via Mason, och sist treesitter-parsers. Starta om när Mason är klar (`:Mason` visar status).

## Plugins

| Plugin | Varför |
|---|---|
| mason.nvim | Installerar språkservrar och verktyg |
| nvim-lspconfig | Färdiga server-configs, används via `vim.lsp.enable` |
| nvim-jdtls | jdtls behöver mer än vanlig LSP |
| nvim-dap | Debug och tester |
| nvim-treesitter | Installerar parsers |
| mini.pick | Sök filer och text |
| mini.files | Filträd |
| mini.extra | LSP-symboler, referenser och diagnostik i pickern |
| mini.diff | Git-ändringar i kanten |
| mini.clue | Visar vilka tangenter som följer efter t.ex. Space |
| spring-boot.nvim | Spring Boot: autocomplete i application.yml/.properties, beans och endpoints |
| codediff.nvim | Diffar i VSCode-stil, ärver färgerna från temat |
| claudecode.nvim | Claude Code i Neovim: ser markeringar och öppna filer, visar ändringar som diffar |
| nightfox.nvim | Tema: dayfox (ljust) och nightfox (mörkt), växla med `<leader>ut` |

I diffen: `öc`/`äc` förra/nästa ändring, `öf`/`äf` förra/nästa fil, `-` stage/unstage, `t` sida vid sida eller inline, `q` stäng, `g?` alla tangenter.

I filträdet: `j`/`k` upp/ner, `l` in i mapp, `Enter` öppna fil och stäng, `h` ut en nivå, `q` stäng. Skapa, byt namn och ta bort genom att redigera raderna som text, och spara med `=`. `g?` visar alla tangenter.

Uppdatera med `:lua vim.pack.update()`.

## Java

JDK:er hittas automatiskt i SDKMAN, mise, asdf, `~/.jdks`, `/usr/lib/jvm` och macOS JavaVirtualMachines, och skickas till jdtls som runtimes. `JAVA_HOME` blir standard om den är satt. Gradle-toolchains styr resten.

Formatering använder `java-style/eclipse-formatter.xml` (profil `m3-java-formatter`).

Checkstyle körs när en Java-fil öppnas eller sparas och visas som diagnostik. Projektets `config/checkstyle/checkstyle.xml` används om den finns, annars `java-style/checkstyle.xml`.

Spring Boot-servern startar bara i projekt som har Spring Boot i bygget.

Debugga en Spring Boot-app: `./gradlew bootRun --debug-jvm`, sedan `<leader>dc` och välj Attach. `<leader>dc` listar också main-klasser som kan startas direkt.

## Statusline

Egen, i `lua/config/statusline.lua`: läge, fil, git-branch och ändrade rader till vänster, LSP-progress, diagnostik, språkservrar, filtyp och position till höger.

## Tangenter

Leader är Space. Standard-Vim är orört.

| Tangent | Gör |
|---|---|
| `ö` / `ä` | `[` / `]`, t.ex. `öd` `äd` diagnostik, `öq` `äq` quickfix |
| `Ö` / `Ä` | `{` / `}` |
| `å` / `Å` | `` ` `` / `^` |
| `-` / `<leader>-` | Filträd vid aktuell fil / i projektroten |
| `<leader>f` `/` `b` `h` `r` | Filer, sök, buffertar, hjälp, senaste sökning |
| `<leader>s` `o` `R` | Symboler i projektet, symboler i filen, referenser |
| `gd` `gD` | Definition, deklaration |
| `K` `grn` `gra` `grr` `gri` `gO` | Inbyggt: hover, byt namn, code action, referenser, implementation, symboler |
| `<leader>cf` | Formatera (prettier för webb, annars LSP) |
| `<leader>e` `<leader>x` | Diagnostik under markören, alla i projektet |
| `<leader>jo` `jv` `jc` `jm` | Organisera imports, extrahera variabel/konstant/metod |
| `<leader>jt` `jn` | Testa klass, testa närmaste metod |
| `<leader>db` `dc` `do` `di` `du` | Brytpunkt, starta/fortsätt, steg över/in/ut |
| `<leader>dk` `ds` `dr` `dq` | Värde, variabler, REPL, avsluta |
| `<leader>vv` `vs` `vm` | Diff: ändringar, stage:ade, mot main (`:CodeDiff <rev>` för resten) |
| `öh` `äh` / `gh` `gH` | Förra/nästa ändring / stage:a, ångra ändring (`gh` funkar även som textobjekt) |
| `<leader>vo` | Visa ändringar inline |
| `<leader>vh` | Historik för filen, eller för markerade rader i visual |
| `<leader>ac` `af` | Claude av/på, fokusera |
| `<leader>ar` `aC` | Återuppta session, fortsätt senaste |
| `<leader>ab` / `<leader>as` | Lägg till filen / skicka markering (i filträdet: lägg till filen) |
| `<leader>aa` `ad` | Godkänn/avvisa Claudes ändring |
| `<leader>gr` `gb` `gt` | Gradle bootRun, build, test (`:Gradle <task>` för resten) |

## Moonlander

Ändringar i Oryx som configen är tänkt för, minst först:

1. Lager 1: `KC_BSLS` blir `SE_BSLS` (skriver annars `'`), och `4` läggs på J-platsen.
2. Höger tumme: Tab blir `MO(1)`. J och K blir vanliga `KC_J`/`KC_K` så att de kan hållas inne.
3. Vänster kant, Q-raden (tom idag): Esc, eventuellt `LCTL_T(KC_ESC)`.
4. Senare: Mac-läge som eget lager i stället för J/K-uppdelningen.
