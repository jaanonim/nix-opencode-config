# Dotfiles AV: OpenCode + Zsh

Osobisty flake Home Manager dla `mateusz.config.alergeek.me`: instrukcje OpenCode,
skill `prototyping`, komenda `/grill-me` i Zsh z Twoim promptem Powerlevel10k.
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
| `~/.agents/skills/prototyping/` | ten flake |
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
  };
}
```

W zewnętrznym flake dodaj input `av-dotfiles.url = "github:OWNER/REPOSITORY"`.
Nie importuj obu modułów osobno, jeżeli importujesz już `homeModules.default`.
`av.shell.promptFile` pozwala podmienić plik Powerlevel10k.

Instrukcje edytuj w `config/instructions/AGENTS.md`, skille w `config/skills/`,
komendy w `config/commands/`. Zmiany publikuj w repozytorium dotfiles — nie
w zarządzanych kopiach na coordinatorze. W `settings` nie zapisuj kluczy API,
konfiguracji infrastrukturalnej ani deklaracji MCP.

Celowo pominięto Worktrunk (AV wymaga jednego checkoutu), konta i routing modeli
autora wave-os, ciężkie narzędzia audio/browser oraz pluginy samoczynnie
wznawiające lub kompaktujące sesje. Źródła i adaptacje: [SOURCES.md](SOURCES.md).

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
