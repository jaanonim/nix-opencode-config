# Dotfiles AV: OpenCode + Zsh

Osobisty flake Home Manager dla `mateusz.config.alergeek.me`: instrukcje OpenCode,
skills i plugin PR watch z wave-os, komenda `/grill-me` i Zsh z Twoim promptem
Powerlevel10k.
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
| `~/.config/opencode/opencode.jsonc`, `cli.json`, `AGENTS.md`, `commands/` | ten flake |
| `~/.config/opencode/plugins/pr-watch.ts` | ten flake |
| wybrane `~/.agents/skills/<nazwa>/`, `~/.agents/notices/wave-os/` | ten flake |
| `~/.zshrc`, `~/.zshenv`, `~/.zprofile`, `~/.p10k.zsh` | moduł shella |

Osobisty plik `.jsonc` uzupełnia infrastrukturalny `.json`. Domyślny model
pozostaje ustawiony przez AV. Agent `av` jest dostępny jako główny i subagent;
wbudowane agenty pozostają dostępne. Nie zmieniamy konfiguracji MCP, providerów,
infrastrukturalnej listy pluginów ani `experimental.workspace_placement`.
Osobno instalujemy plugin `pr-watch` opisany poniżej.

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

### Lokalnie przez direnv (TUI i GUI forka AV)

Flake udostępnia `devShells.x86_64-linux.local`: `opencode` i
`opencode-desktop` z `Alergeek-Ventures/opencode`, przypięte przez `flake.lock`.
Input forka jest pobierany płytko (`shallow=1`), a jego `nixpkgs` używa
`follows = "nixpkgs"` tego flake.
W nadrzędnym katalogu użyj:

```sh
watch_file nix-opencode-config/flake.nix nix-opencode-config/flake.lock
watch_dir nix-opencode-config/config
watch_dir nix-opencode-config/lib
watch_dir nix-opencode-config/modules
watch_dir nix-opencode-config/profiles
watch_dir nix-opencode-config/scripts
watch_dir nix-opencode-config/vendor
use flake ./nix-opencode-config#local
source ./nix-opencode-config/scripts/local-config.sh
unset OPENCODE_CONFIG
```

Po `direnv allow` uruchamiaj `opencode` (TUI) lub `opencode-desktop` (GUI)
z tego terminala. Nie zmienia to instalacji systemowej ani pozycji w menu
aplikacji. Pierwsze wejście może wymagać zbudowania obu aplikacji; prywatny
fork wymaga dostępu Git do repozytorium. Zamknij wcześniej uruchomione GUI,
aby nie przekazało otwarcia do dotychczasowej instancji.

`OPENCODE_CONFIG_SOURCE` wskazuje wygenerowany w Nix store pakiet konfiguracji.
`OPENCODE_CONFIG_DIR` to zapisywalny lokalny katalog `.direnv/opencode-config`,
zamiast zwykłego `~/.config/opencode`. Skrypt automatycznie podłącza wszystkie
elementy pakietu, ale pozostawia `service.json` i inne pliki runtime zapisywalne
i zachowuje je przy przeładowaniu. Osobny projektowy `opencode.json` nie jest
potrzebny. Pakiet zawiera pliki wyliczone z modułu: ustawienia, złożone
instrukcje, komendy, plugin PR watch, wybrane skills i notices. Nie ma osobnej
ręcznej listy ani kopii. Zmiany obserwowanych plików przebudowują środowisko przy następnym
promptcie; nie jest wykonywana aktywacja Home Manager ani zmiana shella.

Lokalny profil dodatkowo ładuje `config/agents.json`: agentów `agent-build`,
`review`, `explore`, `implement`, `mcp-worker` i wybór `agent-build` jako
domyślnego. Ten plik jest źródłem ich promptów i modeli, bez reguł uprawnień; nie jest
włączany do profilu AV aktywowanego przez panel. `config/local.json` zawiera
model główny, MCP i compaction, również wyłącznie dla profilu lokalnego.
Klucz Context7 pozostaje referencją `{env:CONTEXT7_API_KEY}`, nie sekretem
zapisanym w repozytorium lub Nix store.

Profil sandbox/AV (`dev` i `coordinator`) dodatkowo udostępnia subagenta
`cheap-worker` na `cliproxy/morph/dsv41flash-1017` (CLIProxy / Morph).
Służy do małych, jasno opisanych wyszukiwań, edycji i sprawdzeń; ma limit
25 kroków i prompt zakazujący dalszego delegowania oraz operacji Git publikujących
zmiany. To granice roli w prompcie, nie dodatkowe blokady narzędzi.
Nie jest instalowany w profilu lokalnym i nie zmienia modelu głównego.
Provider i dostęp do modelu pozostają zarządzane w panelu; flake nie konfiguruje
kluczy, rozliczeń ani dostępności darmowych tokenów.

Uprawnienia zależą od **środowiska**, nie od roli agenta:

| Profil | Wybór | Polityka |
| --- | --- | --- |
| Lokalny dev shell i domyślny import modułu | `permissionProfile = "local"` | wspólne reguły z `config/permissions.local.json` |
| AV/panel (`dev` i `coordinator`) | `permissionProfile = "sandbox"` | jedna globalna reguła `*` → `allow` |

`profiles/av.nix` wybiera sandbox, a lokalny dev shell jawnie przełącza go na
local. `config/agents.json` nie zawiera nadpisań per agent; wszystkie lokalne
role, w tym dodatkowy agent `av`, dziedziczą tę samą politykę. Podział pracy
manager/reviewer/worker pozostaje w promptach, nie w blokadach narzędzi.

Lokalna polityka jest adaptacją `config/opencode/permissions.json` z dotfiles
NixOS użytkownika; tamten plik nie jest zmieniany ani potrzebny do budowania flake:

- Zwykłe odczyty, wyszukiwanie, skills, sprawdzanie modeli, delegowanie,
  Context7 oraz podstawowe odczytowe polecenia shella są dozwolone.
- Edycje poza `/tmp/opencode`, inne polecenia shella, operacje destrukcyjne
  (także reset z `--hard` i `git clean`), nieznane narzędzia i MCP wymagają zgody.
  Zachowane są zakazy globalnego instalowania pakietów i bezpośredniego
  odczytu `.env`, `.envrc` oraz `.env.*`; `.env.example` można czytać.
- Nie kopiujemy szerokich wyjątków `git branch *`, `find *`, `fd *`, `jq *`
  ani poleceń budujących Nix: mogą zmieniać stan lub uruchamiać kod.
  Przekierowania, odwołania do wrażliwych ścieżek, `--output` i opcje
  uruchamiające pomocnicze programy wymagają zgody także w zwykle dozwolonych
  poleceniach.

To bramki per narzędzie, **nie izolacja systemowa**: reguły `read` nie filtrują
wyników grep ani nie ograniczają plików czytanych przez zatwierdzony shell/MCP.
Nie należy trzymać sekretów w materiale przeszukiwanym przez agenta.
Sandboxowe `allow` usuwa prompty narzędziowe, nie zasady bezpieczeństwa ani
granice zleconego zadania. Późniejsze konfiguracje projektowe i jawne reguły
per agent spoza tego flake mogą zmienić efektywną politykę OpenCode.

Lokalny profil ładuje **19 skills** z
`wave-skills/modules/home/agents/skills`, wraz z ich referencjami i skryptami.
Dodaje też lokalny `cost-aware-delegation`, czyli łącznie **20 skills**.
Pakowanie wyklucza `project-memory`, `camofox-browser` i `delegation`
(ostatniego nie ma w bieżącym lokalnym upstreamie).
Input `wave-skills` jest przypięty w `flake.lock`; aktualizacja:

```sh
nix flake update wave-skills --flake ./nix-opencode-config
```

Nie importujemy modułów Nix upstream ani nie instalujemy zależności runtime
tych skills. Niektóre zawierają workflow autora, wymagania modeli, worktree lub
narzędzi przeglądarkowych — włączenie skilla nie zmienia lokalnych zasad pracy
ani nie oznacza dostępności tych narzędzi lub pełnomocnictw autora. Wspólne
instrukcje wymagają sprawdzenia dostępnych modeli i zastąpienia niedostępnego
modelu skilla odpowiednim dostępnym modelem; brak wymaganego narzędzia jest
blokadą, nie powodem do udawania pełnego workflow. Profil panelu używa
19 skills z vendora, opisanych poniżej.

Oba profile używają `lib/skills.nix`: wspólnych wykluczeń oraz lokalnych
entrypointów z `config/skills/` dla `implementation-design`, `make-evergreen`,
`theory-of-mind`, `full-send`, `full-stop`, `babysit-pr`, `agent-browser`
i `agentic-coding-retro`.
Referencje upstream pozostają dostępne. Pierwszy skill
dotyczy implementacji, drugi ograniczonego refaktoru bez zmiany zachowania,
a trzeci czytelności dla odbiorcy bez historii rozmowy, bez obowiązkowego
delegowania lub konkretnego modelu.
Trzy skills PR traktują plugin jako opcjonalny: bez niego czekają na CI przez
`gh pr checks --watch` z limitem czasu, sprawdzają review i zgłaszają pozostałe
blokady bez obiecywania ciągłego monitorowania.
Instrukcje dla agenta nie ujawniają pochodzenia importu ani nie zakładają
środowiska upstream: browser sprawdza dostępne narzędzia i zależności, a retro
nie rozszerza zakresu historii na podstawie nazwy repozytorium.
Pochodzenie i licencje pozostają w `SOURCES.md`, vendorze i plikach NOTICE.

Oba profile dodają lokalny skill `cost-aware-delegation`, wskazany bezpośrednio
w `AGENTS.md`. Zaleca najtańszego odpowiedniego workera dla ograniczonych zadań
i wielu równoległych subagentów dla niezależnych części pracy. Rodzic odpowiada
za decyzje, integrację i weryfikację; skill respektuje zakazy delegowania danego
agenta, nie zakłada dostępności `cheap-worker` i nie uruchamia ciężkich buildów
równolegle. Drobne zadania można wykonać bez delegowania, gdy narzut jest większy
niż korzyść. Skill nie zmienia konfiguracji modeli ani uprawnień narzędzi.

Sam pakiet konfiguracji można sprawdzić bez budowania aplikacji:

```sh
nix build ./nix-opencode-config#opencode-config --no-link
```

Aktualizacja forka jest świadoma, a nie wykonywana przy każdym wejściu:

```sh
nix flake update opencode-fork --flake ./nix-opencode-config
```

Flake eksportuje `homeModules.default`, `homeModules.opencode` i
`homeModules.shell`. Moduły są opt-in i nie ustawiają tożsamości użytkownika:

```nix
{
  imports = [ inputs.av-dotfiles.homeModules.default ];
  av.shell.enable = true;
  av.opencode = {
    enable = true;
    # Domyślnie "local"; "sandbox" tylko dla zaufanego, jednorazowego środowiska.
    permissionProfile = "local";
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

## Katalog agents z wave-os

`vendor/wave-os/agents/` zawiera **143 pliki** ze snapshotu upstream,
przypiętego do rewizji opisanej w [SOURCES.md](SOURCES.md):
19 skills z referencjami, skryptami i obrazami, instrukcje, moduły Nix i NOTICE.
Usunięto katalogi `project-memory`, `camofox-browser` i `delegation`;
osiem lokalnych entrypointów jest nakładanych podczas pakowania, jak opisano wyżej.

W profilu AV/panelu domyślnie instalowanych jest **20 skills** (19 z vendora
i jeden lokalny):

```text
agent-browser, agentic-coding-retro, babysit-pr, cost-aware-delegation,
elixir, experimental-discovery,
full-send, full-stop, good-css, implementation-design, improve,
leaving-pr-comments, make-evergreen, prototype, prototyping, security-audit,
sol-loop, theory-of-mind, typescript, unslop
```

Wymagania runtime nie są instalowane automatycznie: np. renderowanie filmów
`unslop` wymaga Playwright i ffmpeg, a walidatory `security-audit` Node.js.
Audyt wykonywalnego kodu wymaga też odpowiedniej izolacji.

### PR watch

Oba profile instalują niezmieniony plugin wave-os
`vendor/wave-os/opencode/plugins/pr-watch.ts`, z rewizji podanej w
[SOURCES.md](SOURCES.md). Udostępnia `pr_watch`, `pr_unwatch` i `pr_watches`;
nie zmienia infrastrukturalnej listy `plugins` ani konfiguracji MCP.
Wymaga OpenCode V2 z kompatybilnym API pluginów oraz zalogowanego `gh`
dostępnego w `PATH` procesu serwera. Moduł Home Manager i lokalny dev shell
dostarczają GitHub CLI; flake nie konfiguruje konta ani poświadczeń.

Plugin co minutę sprawdza GitHuba i budzi sesję przy zakończeniu lub błędzie CI,
nowym review lub komentarzu innego konta, konflikcie oraz zamknięciu PR-a.
Monitorowanie kończy się po zamknięciu PR-a, 20 pobudkach lub tygodniu.
Komentarze i review własnego konta nie budzą sesji.
Plugin działa tylko, gdy serwer ma załadowany przynajmniej jeden katalog
(Location). Po wyładowaniu wszystkich nieaktywnych katalogów monitorowanie
pauzuje do ponownego załadowania jednego z nich; nie dodajemy usługi keepalive.
`full-send`, `full-stop` i `babysit-pr` nie wymagają tego pluginu. Jeśli narzędzia
nie są dostępne lub uruchomienie watchera zawiedzie, używają GitHub CLI:
czekanie na CI ma domyślny limit 30 minut, po czym agent sprawdza aktualny PR,
komentarze, wątki inline i review. Watch CI nie monitoruje review ani konfliktów;
pozostała wymagana akceptacja lub inna zewnętrzna blokada jest raportowana
w przekazaniu, bez omijania warunków merge. `full-stop` nigdy nie merguje.
Samo zbudowanie pakietu nie wdraża pluginu na działający serwer.

### Granice importu

Listę można ograniczyć przez `av.opencode.skills`. Instalacja nie jest zgodą na
wykonanie workflow: `full-send`, `full-stop` i `make-evergreen` wymagają jawnego
zlecenia, a `agentic-coding-retro` dotyczy prywatnej historii sesji. Przed użyciem
przeczytaj pełny skill i sprawdź jego wymagania; zasady AV, w tym zakaz tworzenia
dodatkowych worktree, nadal obowiązują.
Sekcje `evidence` i `transcribed-messages` są dołączane do instrukcji AV
w oryginale. Pozostałe pozostają dostępne do przeglądu, ale nie są automatycznie
włączane — zawierają m.in. reguły modeli, hostów i worktree autora.
Wyjątkiem jest opcjonalna sekcja `ui-previews`: po włączeniu używa neutralnej
adaptacji z `config/instructions/ui-previews.md`, bez domen i CLI upstream.

Modułów Nix ze snapshotu **nie importujemy**: odwołują się do reszty wave-os,
konfigurują hostowe MCP i narzędzia. Adapterem jest `modules/opencode.nix`.
Nie instalujemy Worktrunk ani narzędzi audio/browser. Poza opisanym PR watch
nie instalujemy pluginów samoczynnie wznawiających lub kompaktujących sesje.

## Weryfikacja bez wdrożenia

```sh
nix flake check
bash tests/activation.sh
```

Pierwsze polecenie buduje profile testowe `dev` i `coordinator` oraz sprawdza,
że nie zarządzają infrastrukturalnym JSON-em i nie ustawiają modelu głównego, MCP,
providerów, listy pluginów ani eksperymentalnych ustawień. Sprawdza instalację
PR watch, zgodność kopii z przypiętym upstreamem oraz dostępność `gh` w AV.
Sprawdza też model i tryb
`cheap-worker` w AV oraz brak tego agenta w profilu lokalnym. Dodatkowo sprawdza
rozdzielenie polityk local/sandbox dla agentów przy użyciu ewaluatora z przypiętego forka,
frontmatter obu zestawów po 20 skills, brak trzech usuniętych skills,
zgodność lokalnych entrypointów oraz istnienie celów względnych linków Markdown. Nie wykonuje połączeń z
modelami ani MCP; testy nie zmieniają rzeczywistego HOME.

Drugie tworzy osobny HOME pod `/tmp/opencode`, buduje target tak jak panel,
sprawdza ochronę istniejącego `.zshrc`, aktywuje dwukrotnie i testuje zachowanie
infrastrukturalnego JSON-a, instalację pluginu, `gh` oraz start Zsh. Nie uruchamia OpenCode ani nie
potwierdza połączeń z usługami AV. Zachowuje logi i testowy HOME do inspekcji.
Interaktywny Zsh jest uruchamiany w pseudoterminalu przez `script` (util-linux),
żeby testować ZLE w warunkach terminalowych, także w CI.

Workflow `.github/workflows/checks.yml` uruchamia przy pushu i pull requeście
`nix flake check`, buduje pakiet `opencode-config` oraz wykonuje test aktywacji.
Nie buduje aplikacji OpenCode ani nie wdraża konfiguracji na coordinatorze.

Po podpięciu w panelu wymagany jest smoke test rzeczywistego coordinatora
i nowego sandboxa: połączenia MCP/providerów, działający Incus, widoczny skill
i komenda oraz prompt w interaktywnym Zsh.

## Wycofanie

Najprościej przywrócić poprzedni commit dotfiles i poczekać na synchronizację.
Samo wyczyszczenie pola Dotfiles **nie usuwa** już aktywowanych plików.
Pełne usunięcie powinno być osobną, świadomą zmianą profilu Home Manager,
z kopią poprzedniej konfiguracji; nie kasuj całego `~/.config/opencode`.
