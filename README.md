# Dotfiles AV: OpenCode + Zsh

Osobisty flake Home Manager dla `mateusz.config.alergeek.me`: instrukcje OpenCode,
skills z wave-os, komenda `/grill-me` i Zsh z Twoim promptem Powerlevel10k.
Obsługiwany profil AV: **x86_64-linux**, Ubuntu z multi-user Nix.

## Podpięcie do panelu

1. Opublikuj ten katalog jako **publiczne** repozytorium GitHub, razem z
   `flake.lock`. Nie umieszczaj tu sekretów. Nazwa repozytorium jest dowolna.
2. W <https://mateusz.config.alergeek.me/> → **Dotfiles** ustaw:

   | Pole | Wartość |
   | --- | --- |
   | Repository | `OWNER/REPOSITORY` — faktyczna nazwa opublikowanego repo |
   | Kind | `nix` |
   | Target / output | `mateusz` |

   Target to nazwa wyjścia, **nie** pełna ścieżka `homeConfigurations...`.
3. Koordynator stosuje dotfiles cyklicznie (co 30 minut). Obraz sandboxów
   również wymaga odświeżenia; sprawdź nowy sandbox, nie zakładaj natychmiastowej
   aktualizacji już uruchomionych sesji.
4. Sprawdź obecność osobistego `opencode.jsonc`, instrukcji, `/grill-me` i skilla.
   W terminalu uruchom `zsh`, żeby zobaczyć prompt.

Panel wykonuje odpowiednik:

```sh
nix --extra-experimental-features 'nix-command flakes' build \
  --impure --refresh --no-link --print-out-paths \
  'github:OWNER/REPOSITORY#homeConfigurations.mateusz.activationPackage'
# Następnie uruchamia <otrzymana-ścieżka>/activate.
```

`USER` i `HOME` pochodzą z procesu aktywacji: ten sam target obsługuje `dev`
w sandboxie oraz `coordinator` w `/var/lib/coordinator`. Nie uruchamiaj go
jako root. Flake nie wykonuje `chsh`, nie zmienia systemowego shella ani usług.
Nie aktywuj profilu AV na swoim laptopie — do lokalnego użycia importuj moduły.

## Co należy do kogo

| Pliki / ustawienia | Właściciel |
| --- | --- |
| `~/.config/opencode/opencode.json`, providery, MCP, Incus, sekrety, instalacja OpenCode | infrastruktura AV / panel |
| `~/.config/opencode/opencode.jsonc`, `AGENTS.md`, `commands/` | ten flake |
| wybrane `~/.agents/skills/<nazwa>/`, `~/.agents/notices/wave-os/` | ten flake |
| `~/.zshrc`, `~/.zshenv`, `~/.zprofile`, `~/.p10k.zsh` | moduł shella |

Osobisty plik `.jsonc` uzupełnia infrastrukturalny `.json`. Domyślny model
pozostaje ustawiony przez AV. Agent `av` jest dostępny jako główny i subagent;
wbudowane agenty pozostają dostępne. Nie zmieniamy konfiguracji MCP, providerów,
pluginów ani `experimental.workspace_placement`.

Nie ma automatycznego nadpisywania cudzych plików (`force = true`).
Jeśli aktywacja zgłosi kolizję, zachowaj kopię i świadomie rozstrzygnij, który
plik ma być zarządzany przez Home Manager. Nie usuwaj infrastrukturalnego JSON-a.

## Shell i prompt

- Zsh, Oh My Zsh, autosugestie, podświetlanie składni i współdzielona historia.
- Powerlevel10k z niezmienionym `config/p10k.zsh` z Twojej konfiguracji NixOS.
- Fzf oraz Zoxide (inteligentne `cd`).
- Bez prywatnych aliasów SSH, usług desktopowych i zmiany login shella.

Font z ikonami musi być dostępny w **terminalu wyświetlającym sesję**.
Przy połączeniu SSH instalacja fontu wyłącznie w sandboxie nie zmieni jego
wyglądu. Konfiguracja prompta używa `nerdfont-complete`; dobierz Nerd Font
w swoim terminalu. Sam flake nie instaluje fontów ani emulatora terminala.

## Ponowne użycie i zmiany

Flake eksportuje `homeModules.default`, `homeModules.opencode` i
`homeModules.shell`. Moduły są opt-in i nie ustawiają tożsamości użytkownika:

```nix
{
  imports = [ inputs.av-dotfiles.homeModules.default ];
  av.shell.enable = true;
  av.opencode = {
    enable = true;
    # Opcjonalnie: identyfikator modelu dostępnego na Twoim coordinatorze.
    # model = "provider/model";
    settings = { };
    # Opcjonalnie zastąp listę domyślną:
    # skills = [ "typescript" "good-css" "implementation-design" ];
    # upstreamInstructions = [ "evidence" "transcribed-messages" ];
  };
}
```

W zewnętrznym flake dodaj input `av-dotfiles.url = "github:OWNER/REPOSITORY"`.
Nie importuj obu modułów osobno, jeżeli importujesz już `homeModules.default`.
`av.shell.promptFile` pozwala podmienić plik Powerlevel10k.

Instrukcje AV edytuj w `config/instructions/AGENTS.md`, listę skills i sekcji
upstream wybieraj przez opcje modułu, komendy edytuj w `config/commands/`.
Zmiany publikuj w repozytorium dotfiles — nie
w zarządzanych kopiach na coordinatorze. W `settings` nie zapisuj kluczy API,
konfiguracji infrastrukturalnej ani deklaracji MCP.

## Pełny katalog agents z wave-os

`vendor/wave-os/agents/` zawiera **wszystkie 148 plików** z podanego katalogu
upstream, przypięte do rewizji opisanej w [SOURCES.md](SOURCES.md):
22 skills z referencjami, skryptami i obrazami, instrukcje, moduły Nix i NOTICE.
Nie są to skrócone wersje.

Domyślnie instalowanych jest **11 skills**:

```text
babysit-pr, elixir, experimental-discovery, good-css, implementation-design,
leaving-pr-comments, prototype, prototyping, security-audit, typescript, unslop
```

Wymagania runtime nie są instalowane automatycznie: np. renderowanie filmów
`unslop` wymaga Playwright i ffmpeg, a walidatory `security-audit` Node.js.
Audyt wykonywalnego kodu wymaga też odpowiedniej izolacji. `babysit-pr` bez
`pr_watch` obsługuje bieżący stan, bez ciągłego monitorowania.

Pozostałe skills są zachowane, lecz wymagają świadomego opt-in przez
`av.opencode.skills`:

| Skill | Powód wyłączenia domyślnego |
| --- | --- |
| `agent-browser`, `camofox-browser` | wymagają dodatkowych narzędzi / hostowej usługi przeglądarki |
| `delegation`, `theory-of-mind`, `sol-loop` | narzucają konkretny workflow lub modele autora |
| `full-send`, `full-stop` | wymagają dodatkowych narzędzi i przepływu `sol-loop` |
| `improve` | wariant execute wymaga osobnego worktree, sprzecznego z AV |
| `agentic-coding-retro`, `make-evergreen`, `project-memory` | administracja historią, szerokie przebudowy lub lokalna pamięć Claude |

Przed włączeniem przeczytaj pełny skill i sprawdź jego wymagania.
Sekcje `evidence` i `transcribed-messages` są dołączane do instrukcji AV
w oryginale. Pozostałe pozostają dostępne do przeglądu, ale nie są automatycznie
włączane — zawierają m.in. reguły modeli, hostów i worktree autora.

Modułów Nix ze snapshotu **nie importujemy**: odwołują się do reszty wave-os,
konfigurują hostowe MCP i narzędzia. Adapterem jest `modules/opencode.nix`.
Nie instalujemy Worktrunk, narzędzi audio/browser ani pluginów samoczynnie
wznawiających lub kompaktujących sesje.

## Weryfikacja bez wdrożenia

```sh
nix flake check
bash tests/activation.sh
```

Pierwsze polecenie buduje profile testowe `dev` i `coordinator` oraz sprawdza,
że nie zarządzają infrastrukturalnym JSON-em i nie ustawiają modeli, MCP,
providerów, pluginów ani eksperymentalnych ustawień.

Drugie tworzy osobny HOME pod `/tmp/opencode`, buduje target tak jak panel,
sprawdza ochronę istniejącego `.zshrc`, aktywuje dwukrotnie i testuje zachowanie
infrastrukturalnego JSON-a oraz start Zsh. Nie uruchamia OpenCode ani nie
potwierdza połączeń z usługami AV. Zachowuje logi i testowy HOME do inspekcji.

Po podpięciu w panelu wymagany jest smoke test rzeczywistego coordinatora
i nowego sandboxa: połączenia MCP/providerów, działający Incus, widoczny skill
i komenda oraz prompt w interaktywnym Zsh.

## Wycofanie

Najprościej przywrócić poprzedni commit dotfiles i poczekać na synchronizację.
Samo wyczyszczenie pola Dotfiles **nie usuwa** już aktywowanych plików.
Pełne usunięcie powinno być osobną, świadomą zmianą profilu Home Manager,
z kopią poprzedniej konfiguracji; nie kasuj całego `~/.config/opencode`.
