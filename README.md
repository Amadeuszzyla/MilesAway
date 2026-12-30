# MilesAway — dziennik podróży

**MilesAway to aplikacja turystyczna będąca osobistym dziennikiem podróży. Docelowo użytkownik będzie dokumentować odbyte podróże, oglądać je na interaktywnej mapie i przeglądać statystyki z całej historii lub wybranego roku.**

Celem aplikacji jest stworzenie miejsca, w którym użytkownik może zobaczyć, gdzie był, jakie państwa odwiedził i jakimi środkami transportu podróżował na przestrzeni lat.

System obejmuje:

- aplikację mobilną napisaną we Flutterze,
- REST API przygotowane w Laravel,
- webowy panel administracyjny oparty na Filament,
- relacyjną bazę danych PostgreSQL,
- integracje z zewnętrznymi usługami mapowymi.

## Repozytoria projektu

Projekt MilesAway rozwijany jest w dwóch osobnych repozytoriach.

| Repozytorium | Odpowiedzialność |
|---|---|
| [MilesAway](https://github.com/Amadeuszzyla/MilesAway) | Aplikacja mobilna Flutter |
| [MilesAway_Travel_Journal_Api](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api) | Backend, REST API, PostgreSQL i panel administracyjny |

Każde repozytorium posiada własną historię Git, zależności,
konfigurację środowiska oraz workflow GitHub Actions.

## Cel projektu

MilesAway ma pełnić funkcję osobistego dziennika podróży.

Użytkownik powinien mieć możliwość zapisania podróży składającej się z wielu miejsc i odcinków, określenia transportu dla każdego odcinka oraz późniejszego przeglądania swojej historii na mapie.

Najważniejszym rezultatem projektu jest działająca aplikacja z czytelnym interfejsem, wiarygodną prezentacją tras i statystykami obejmującymi wiele lat podróżowania.

Projekt API i panelu administracyjnego realizowany jest w ramach przedmiotu **Projekt zespołowy** i jest powiązany z aplikacją realizowaną w ramach przedmiotu **Programowanie urządzeń mobilnych**.

## Stan implementacji

### Aplikacja mobilna

- [x] Inicjalizacja projektu Flutter.
- [x] Podstawowa struktura katalogów.
- [x] Motyw graficzny MilesAway.
- [x] Współdzielone komponenty interfejsu.
- [x] Podstawowa obsługa stanów interfejsu.
- [x] Nawigacja pomiędzy ekranami.
- [x] Podstawowe ekrany aplikacji.
- [x] Testy widgetów.
- [x] Automatyczne formatowanie, analiza i testy w CI.
- [x] Budowanie debug APK w GitHub Actions.

### Backend

- [x] Inicjalizacja projektu Laravel.
- [x] Środowisko Docker i Laravel Sail.
- [x] Konfiguracja PostgreSQL.
- [x] Endpoint kontrolny API.
- [x] Specyfikacja OpenAPI.
- [x] Swagger UI.
- [x] Podstawowe testy i kontrole jakości w CI.

### Funkcjonalności planowane lub rozwijane

- [ ] Integracja aplikacji mobilnej z REST API.
- [ ] Uwierzytelnianie użytkowników.
- [ ] Zarządzanie profilem.
- [ ] Zarządzanie podróżami.
- [ ] Obsługa punktów i odcinków.
- [ ] Integracja z interaktywną mapą.
- [ ] Obliczanie statystyk podróży.
- [ ] Przeglądanie publicznych profili.
- [ ] Panel administracyjny Filament.

> [!NOTE]
> Poniższe sekcje opisują docelowy zakres funkcjonalny projektu.
> Dostępność ekranu lub elementu interfejsu nie oznacza
> ukończenia związanej z nim logiki biznesowej.

## Funkcjonalności

### Konta użytkowników

- Rejestracja, logowanie i wylogowywanie.
- Weryfikacja adresu e-mail.
- Resetowanie hasła za pomocą wiadomości e-mail.
- Edycja podstawowych danych profilu.
- Zmiana adresu e-mail i hasła.
- Usuwanie własnego konta.
- Ustawianie profilu jako publiczny lub prywatny.
- Przeglądanie podróży innych użytkowników, jeśli ich profile są publiczne.
- Kontrola dostępu do danych po stronie API.

Domyślnie profil użytkownika jest prywatny.

Publiczne profile będą dostępne dla zalogowanych użytkowników.
Adres e-mail pozostaje ukryty przed innymi użytkownikami.

### Zarządzanie podróżami

- Dodawanie, przeglądanie, edytowanie i usuwanie podróży.
- Zapisywanie nazwy, daty lub zakresu dat oraz opcjonalnego opisu.
- Dodawanie wielu punktów do jednej podróży.
- Określanie kolejności odwiedzanych miejsc.
- Wybieranie środka transportu osobno dla każdego odcinka.
- Obsługa powrotów do wcześniej odwiedzonych miejsc.
- Oznaczanie punktów jako tranzyt lub przesiadka.
- Aktualizowanie odcinków po zmianie kolejności punktów.
- Zapisywanie podróży obejmującej pojedyncze miejsce.

### Interaktywna mapa

- Wyświetlanie pojedynczej podróży wraz z punktami i odcinkami.
- Wyświetlanie wszystkich podróży użytkownika na jednej mapie.
- Rozróżnianie transportu za pomocą kolorów, ikon lub stylów linii.
- Przybliżanie mapy i przeglądanie szczegółów tras.
- Automatyczne rozpoznawanie odwiedzonych państw na podstawie zapisanych podróży.
- Wyróżnianie odwiedzonych państw z wykorzystaniem danych ich granic.

### Statystyki podróżnicze

Statystyki obejmują **całą historię podróży** lub **wybrany rok kalendarzowy**:

- liczbę odbytych podróży,
- liczbę odwiedzonych państw,
- listę odwiedzonych państw,
- liczbę odwiedzonych miejsc,
- łączny przebyty dystans,
- dystans pokonany poszczególnymi środkami transportu.

#### Zasady obliczania statystyk

- Podróż przypisywana jest do roku jej rozpoczęcia.
- Dystans przypisywany jest do daty danego odcinka.
- Odwiedzone miejsca i państwa przypisywane są do daty wizyty.
- Wielokrotne odwiedzenie tego samego miasta nie zwiększa liczby unikalnych odwiedzonych miast.
- Kilka punktów znajdujących się w tym samym mieście traktowane jest jako jedno odwiedzone miasto.
- Punkty oznaczone jako tranzyt lub przesiadka są pomijane przy zliczaniu odwiedzonych miejsc.
- Podróż obejmująca pojedynczy punkt może mieć dystans równy zero.

### Panel administracyjny

Webowy panel administracyjny Filament będzie służył do zarządzania kontami użytkowników.

Planowany zakres obejmuje:

- logowanie administratora,
- przeglądanie i wyszukiwanie użytkowników,
- blokowanie kont,
- odblokowywanie kont,
- kontrolę dostępu do operacji administracyjnych.

Zablokowanie konta powinno powodować unieważnienie aktywnych sesji użytkownika oraz ukrycie jego podróży z zachowaniem zapisanych danych.

Odblokowanie konta powinno przywracać dostęp do danych zgodnie z ustawieniami prywatności.

Administrator nie ma dostępu do haseł użytkowników ani możliwości edytowania ich podróży.

Zwykłe konto użytkownika nie przyznaje dostępu do panelu administracyjnego.

## Środki transportu

| Środek transportu | Sposób prezentacji |
|---|---|
| Samochód | Trasa wyznaczana po rzeczywistej sieci dróg |
| Samolot | Bezpośrednie połączenie między punktami przedstawione na mapie jako łuk |
| Pociąg | Połączenie przedstawione linią prostą |
| Inne | Uproszczone połączenie między punktami |

Transport jest przypisywany do **odcinka podróży**.

Jedna podróż może składać się z wielu odcinków realizowanych różnymi środkami transportu.

Dystans samochodowy powinien pochodzić z silnika wyznaczania tras.

Dla pozostałych środków transportu wykorzystywane będą odległości geograficzne pomiędzy punktami, oznaczane jako wartości przybliżone.

Brak możliwości wyznaczenia trasy samochodowej powinien być jawnie komunikowany użytkownikowi.

Linia prosta nie może być przedstawiana jako poprawnie wyznaczona trasa drogowa.

## Przykładowa podróż

| Kolejność | Odcinek | Transport |
|---|---|---|
| 1 | Legnica → Berlin | Samochód |
| 2 | Berlin → Majorka | Samolot |
| 3 | Zwiedzanie Majorki — kilka punktów | Samochód |
| 4 | Majorka → Berlin | Samolot |
| 5 | Berlin → Legnica | Samochód |

Każdy odcinek zachowuje własny środek transportu, geometrię i dystans.

## Stack technologiczny

| Obszar | Technologia | Status |
|---|---|---|
| Backend | PHP ^8.3, Laravel ^13.17 | Skonfigurowane |
| Uwierzytelnianie API | Laravel Sanctum ^4.0 | Zależność zainstalowana |
| Panel administracyjny | Laravel Filament ^5.11 | Zależność zainstalowana |
| Aplikacja mobilna | Flutter 3.47.9 | Wersja wykorzystywana w CI |
| Język aplikacji mobilnej | Dart ^3.13.7 | Skonfigurowane |
| Środowisko mobilne | Android Studio | Wybrane |
| Baza danych | PostgreSQL 18 | Skonfigurowane |
| Konteneryzacja | Docker, Docker Compose, Laravel Sail | Skonfigurowane |
| Runtime kontenera Laravel | PHP 8.5 | Skonfigurowane |
| Dokumentacja API | OpenAPI 3.0.3, Swagger UI | Dostępne |
| Mapa mobilna | Pakiet mapowy kompatybilny z Flutterem | Planowana integracja |
| Wyznaczanie tras | OpenRouteService lub OSRM | Rozpatrywane rozwiązania |
| Geokodowanie | Nominatim, Photon lub inny dostawca | Rozpatrywane rozwiązania |
| Granice państw | GeoJSON, np. Natural Earth | Planowana integracja |
| Testy backendu | PHPUnit | Skonfigurowane |
| Testy mobilne | flutter_test | Skonfigurowane |
| Testy integracyjne | integration_test | Planowane |
| Formatowanie PHP | Laravel Pint | Skonfigurowane |
| Jakość kodu Dart | dart format, flutter analyze | Skonfigurowane |
| Continuous Integration | GitHub Actions | Skonfigurowane |
| Sprawozdanie | LaTeX | W ramach dokumentacji projektu |

## Architektura

Docelowa architektura systemu:

```mermaid
flowchart TD
    Mobile["Flutter"]
    Browser["Administrator"]

    subgraph Server["Środowisko serwerowe"]
        API["REST API Laravel"]
        Admin["Filament"]
        Auth["Sanctum"]
        Domain["Logika aplikacji"]
        Database[("PostgreSQL 18")]
    end

    Services["Usługi mapowe"]

    Mobile -->|HTTPS / JSON| API
    Browser -->|HTTPS| Admin
    API --> Auth
    API --> Domain
    Admin --> Domain
    Domain --> Database
    Domain --> Services
```

Usługi mapowe obejmują między innymi geokodowanie
i wyznaczanie tras.

Aplikacja mobilna komunikuje się z backendem przez REST API.
Dostęp do bazy danych realizowany jest przez backend.

## Struktura projektu

Projekt składa się z dwóch niezależnych repozytoriów Git.

Zalecana lokalna struktura katalogów:

```text
MilesAway-Project/
├── MilesAway/
│   ├── .github/
│   ├── mobile/
│   ├── CONTRIBUTING.md
│   └── README.md
│
└── MilesAway_Travel_Journal_Api/
    ├── .github/
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    ├── docs/
    ├── resources/
    ├── routes/
    ├── tests/
    ├── .env.example
    ├── compose.yaml
    ├── composer.json
    ├── Dockerfile
    └── README.md
```

### Aplikacja mobilna

Aplikacja Flutter odpowiada za interfejs użytkownika,
formularze, prezentację map i statystyk oraz komunikację z API.

Aktualna struktura głównych katalogów aplikacji:

```text
mobile/
├── android/
├── lib/
│   ├── app/
│   │   └── app.dart
│   ├── core/
│   │   ├── theme/
│   │   │   ├── app_colors.dart
│   │   │   └── app_theme.dart
│   │   └── widgets/
│   │       ├── app_state_view.dart
│   │       ├── paper_card.dart
│   │       └── scenic_header.dart
│   ├── features/
│   │   ├── account/
│   │   ├── map/
│   │   ├── navigation/
│   │   ├── profile/
│   │   ├── stats/
│   │   └── trips/
│   └── main.dart
├── test/
└── pubspec.yaml
```

| Katalog | Odpowiedzialność |
|---|---|
| `app/` | Konfiguracja głównej aplikacji |
| `core/theme/` | Kolorystyka i motyw graficzny |
| `core/widgets/` | Współdzielone komponenty interfejsu |
| `features/account/` | Ekran konta |
| `features/map/` | Ekran mapy |
| `features/navigation/` | Nawigacja aplikacji |
| `features/profile/` | Ekran profilu |
| `features/stats/` | Ekran statystyk |
| `features/trips/` | Ekran podróży |
| `test/` | Testy aplikacji |

### API Laravel

Docelowo odpowiada za:

- uwierzytelnianie i autoryzację,
- walidację danych,
- zarządzanie profilami i podróżami,
- egzekwowanie prywatności,
- integrację z usługami zewnętrznymi,
- obliczanie statystyk.

Wybranym mechanizmem uwierzytelniania aplikacji mobilnej
są tokeny Laravel Sanctum.

### Panel Filament

Zapewni webowy interfejs administracyjny do zarządzania kontami
użytkowników i ich blokadami.

Panel będzie korzystać ze wspólnych reguł autoryzacji backendu.

Planowanym mechanizmem logowania do panelu jest sesja webowa.

### PostgreSQL

Baza danych będzie przechowywać dane użytkowników,
podróży, punktów, odcinków oraz informacje potrzebne
do prezentowania map i statystyk.

## Interfejs użytkownika

Kierunek wizualny MilesAway to nowoczesny flat design
z prostymi ilustracjami i warstwowym krajobrazem **paper cut-out**.

Założenia stylistyczne:

- ciepła paleta beżu, brązu, złota i leśnej zieleni,
- zaokrąglone karty,
- subtelne cienie,
- delikatna faktura,
- czytelne formularze,
- prosta i intuicyjna nawigacja.

### Aktualnie dostępna nawigacja

- Podróże,
- Mapa,
- Statystyki,
- Profil,
- Konto.

### Docelowe ekrany

- logowanie i rejestracja,
- ekran główny,
- lista podróży,
- dodawanie i edycja podróży,
- szczegóły podróży z mapą,
- mapa wszystkich podróży,
- statystyki,
- profil i ustawienia prywatności,
- przeglądanie publicznych profili i ich podróży.

## Podgląd interfejsu

Projekt interfejsu MilesAway przygotowano w Figmie.

Przedstawione ekrany są makietami i mogą różnić się
od aktualnej implementacji.

[Zobacz projekt w Figmie](https://www.figma.com/proto/nSX2TDl5FtEVm8SDGntw0F/Untitled?node-id=1-3&t=BXHsufh2riFxy2p7-1&scaling=contain&content-scaling=responsive&page-id=0%3A1&starting-point-node-id=1%3A3)

## Wymagania

### Backend i panel administracyjny

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) z Docker Compose v2 — Windows/macOS.
- Docker Engine i Docker Compose v2 — Linux.
- WSL 2 — zalecane dla Laravel Sail na Windows.
- Git.

Środowisko kontenerowe dostarcza PHP, Composer oraz PostgreSQL.

Do uruchomienia backendu bez kontenerów potrzebne są również:

- PHP zgodne z wymaganiami `composer.json` i `composer.lock`,
- wymagane rozszerzenia PHP,
- Composer,
- PostgreSQL 18,
- Node.js i npm, jeżeli wymagane jest budowanie zasobów.

### Aplikacja mobilna

- [Flutter SDK](https://docs.flutter.dev/get-started/install).
- Dart SDK zgodne z `pubspec.yaml`.
- [Android Studio](https://developer.android.com/studio).
- Android SDK.
- Android SDK Platform-Tools.
- Emulator Android lub urządzenie z włączonym debugowaniem USB.

Wersja Flutter wykorzystywana w CI to `3.47.9`.

Aplikację mobilną uruchamiamy bezpośrednio przez Flutter
na komputerze deweloperskim.

Docker obsługuje środowisko backendu i bazy danych.

## Pobranie projektu

Utwórz katalog roboczy:

```bash
mkdir MilesAway-Project
cd MilesAway-Project
```

Sklonuj repozytorium aplikacji mobilnej:

```bash
git clone https://github.com/Amadeuszzyla/MilesAway.git
```

Sklonuj repozytorium backendu:

```bash
git clone https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api.git
```

## Uruchomienie lokalne — backend

Pełna instrukcja backendu dostępna jest w:

[README backendu](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api#readme)

Poniższe polecenia wykonuj w terminalu Bash.
W przypadku Windows wykorzystaj WSL 2.

### 1. Przejdź do katalogu backendu

```bash
cd MilesAway_Travel_Journal_Api
```

### 2. Skonfiguruj zmienne środowiskowe

```bash
cp .env.example .env
```

Przykładowa konfiguracja Laravel dla środowiska Docker:

```dotenv
APP_NAME=MilesAway
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost:8000
APP_PORT=8000

DB_CONNECTION=pgsql
DB_HOST=pgsql
DB_PORT=5432
DB_DATABASE=milesaway
DB_USERNAME=sail
DB_PASSWORD=WPISZ_WLASNE_HASLO

FORWARD_DB_PORT=5432
```

Odkomentuj wymagane zmienne PostgreSQL i zastąp
`WPISZ_WLASNE_HASLO` własnym lokalnym hasłem.

`DB_HOST=pgsql` oznacza nazwę usługi bazy danych
w wewnętrznej sieci Docker.

Nie nadpisuj istniejącego `.env` podczas kolejnych uruchomień.

### 3. Zainstaluj zależności backendu

Przy pierwszym uruchomieniu wykorzystaj tymczasowy kontener Composer:

```bash
docker run --rm \
    -u "$(id -u):$(id -g)" \
    -v "$(pwd):/var/www/html" \
    -w /var/www/html \
    laravelsail/php83-composer:latest \
    composer install --ignore-platform-reqs --no-scripts
```

### 4. Zbuduj i uruchom kontenery

```bash
./vendor/bin/sail up -d --build
```

Sprawdź stan usług:

```bash
./vendor/bin/sail ps
```

Poczekaj na gotowość PostgreSQL.

| Usługa | Przeznaczenie |
|---|---|
| `laravel.test` | Aplikacja Laravel |
| `pgsql` | PostgreSQL 18 |

Sprawdź zależności w docelowym środowisku:

```bash
./vendor/bin/sail composer install
./vendor/bin/sail composer check-platform-reqs
```

### 5. Wygeneruj klucz aplikacji

Przy pierwszym uruchomieniu, jeśli `APP_KEY` jest pusty:

```bash
./vendor/bin/sail artisan key:generate
```

Wyczyść zapamiętaną konfigurację:

```bash
./vendor/bin/sail artisan config:clear
```

### 6. Przygotuj bazę danych

```bash
./vendor/bin/sail artisan migrate
```

Sprawdź stan migracji:

```bash
./vendor/bin/sail artisan migrate:status
```

Jeżeli projekt zawiera odpowiednie seedery z lokalnymi
danymi demonstracyjnymi:

```bash
./vendor/bin/sail artisan db:seed
```

### 7. Konto administratora

Po zakończeniu konfiguracji panelu Filament konto administratora
będzie można utworzyć poleceniem:

```bash
./vendor/bin/sail artisan make:filament-user
```

Dostęp użytkownika do panelu musi być zgodny z regułami
autoryzacji administratora.

### 8. Weryfikacja backendu

```bash
curl -i http://localhost:8000/api/v1/health
```

Oczekiwany rezultat to HTTP 200 oraz odpowiedź:

```json
{
    "status": "ok",
    "timestamp": "2026-12-13T10:00:00Z"
}
```

Wartość `timestamp` zależy od bieżącego czasu serwera.

## Uruchomienie aplikacji mobilnej

Otwórz osobny terminal.

Z katalogu `MilesAway-Project` przejdź do katalogu aplikacji:

```bash
cd MilesAway/mobile
```

Jeżeli terminal znajduje się już w głównym katalogu
repozytorium MilesAway:

```bash
cd mobile
```

### 1. Sprawdź środowisko

```bash
flutter --version
dart --version
flutter doctor -v
```

W razie potrzeby zaakceptuj licencje Android SDK:

```bash
flutter doctor --android-licenses
```

### 2. Pobierz zależności

```bash
flutter pub get
```

### 3. Uruchom emulator Android

1. Otwórz Android Studio.
2. Przejdź do Device Manager.
3. Wybierz Create Virtual Device.
4. Wybierz model urządzenia.
5. Pobierz zgodny obraz systemu Android.
6. Zakończ konfigurację.
7. Uruchom emulator.

Lista skonfigurowanych emulatorów:

```bash
flutter emulators
```

Uruchomienie emulatora z terminala:

```bash
flutter emulators --launch ID_EMULATORA
```

Sprawdź dostępne urządzenia:

```bash
flutter devices
```

Uruchom aplikację:

```bash
flutter run
```

W przypadku kilku dostępnych urządzeń:

```bash
flutter run -d ID_URZADZENIA
```

Przykład:

```bash
flutter run -d emulator-5554
```

### 4. Uruchom aplikację na fizycznym telefonie

1. Otwórz ustawienia telefonu.
2. Przejdź do informacji o urządzeniu.
3. Aktywuj opcje programistyczne.
4. Włącz debugowanie USB.
5. Podłącz telefon przewodem obsługującym transmisję danych.
6. Zaakceptuj połączenie z zaufanym komputerem.

Sprawdź połączenie:

```bash
adb devices
```

```bash
flutter devices
```

Uruchom aplikację:

```bash
flutter run -d ID_URZADZENIA
```

### 5. Weryfikacja działania

Po uruchomieniu aplikacji powinien zostać wyświetlony
interfejs MilesAway.

Sprawdź możliwość przechodzenia pomiędzy ekranami:

- Podróże,
- Mapa,
- Statystyki,
- Profil,
- Konto.

## Konfiguracja API

### Adres API

Adres backendu zależy od urządzenia i środowiska uruchomieniowego.

| Środowisko | Przykładowy adres API |
|---|---|
| Komputer deweloperski | `http://localhost:8000/api/v1` |
| Emulator Android Studio | `http://10.0.2.2:8000/api/v1` |
| Telefon przez USB i ADB Reverse | `http://127.0.0.1:8000/api/v1` |
| Telefon w tej samej sieci | `http://ADRES_IP_KOMPUTERA:8000/api/v1` |
| Środowisko na VPS | `https://DOMENA_API/api/v1` |

Przykłady zakładają ustawienie `APP_PORT=8000`
w konfiguracji backendu.

### Emulator Android

Standardowy emulator Android Studio wykorzystuje adres
`10.0.2.2` do komunikacji z komputerem gospodarzem.

W przeglądarce emulatora otwórz:

```text
http://10.0.2.2:8000/api/v1/health
```

### Telefon przez USB

Skonfiguruj przekierowanie portu:

```bash
adb reverse tcp:8000 tcp:8000
```

W przeglądarce telefonu otwórz:

```text
http://127.0.0.1:8000/api/v1/health
```

Lista aktywnych przekierowań:

```bash
adb reverse --list
```

Usunięcie przekierowania:

```bash
adb reverse --remove tcp:8000
```

### Telefon w sieci lokalnej

Telefon i komputer powinny być podłączone do tej samej
zaufanej sieci lokalnej.

Sprawdź adres IP komputera.

Windows:

```powershell
ipconfig
```

Linux:

```bash
ip addr
```

Przykładowy adres:

```text
http://192.168.1.100:8000/api/v1/health
```

Backend musi być dostępny z sieci lokalnej,
a zapora powinna zezwalać na wymagane połączenie.

Dostęp do PostgreSQL z telefonu nie jest potrzebny.

### Docelowa konfiguracja klienta HTTP

Planowany sposób przekazywania adresu API wykorzystuje
parametr `--dart-define`.

Emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

Telefon przez USB:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

Telefon przez Wi-Fi:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.100:8000/api/v1
```

> [!IMPORTANT]
> Obsługa `API_BASE_URL` wymaga implementacji klienta HTTP
> oraz odczytania konfiguracji w kodzie Dart,
> np. za pomocą `String.fromEnvironment`.
>
> Na obecnym etapie dostępność backendu z urządzenia
> weryfikujemy w przeglądarce.
>
> Test przeglądarkowy potwierdza dostępność sieciową API.
> Pełna integracja aplikacji mobilnej wymaga osobnego testu.

Lokalne połączenia HTTP mogą wymagać dodatkowej konfiguracji Androida ograniczonej do wariantu debug.

Środowisko udostępniane użytkownikom powinno korzystać z HTTPS.

## Dostęp do systemu

Przy opisanej konfiguracji lokalnej:

| Element | Adres lub sposób uruchomienia |
|---|---|
| Backend | http://localhost:8000 |
| Health check Laravel | http://localhost:8000/up |
| Health check API | http://localhost:8000/api/v1/health |
| Swagger UI | http://localhost:8000/docs |
| OpenAPI | http://localhost:8000/docs/openapi.yaml |
| Panel Filament | `http://localhost:8000/admin` — po konfiguracji panelu |
| Aplikacja mobilna | Emulator lub telefon, uruchomienie przez Flutter |
| PostgreSQL z komputera | `localhost:5432` |
| PostgreSQL z backendu | `pgsql:5432` |

MilesAway nie wymaga osobnego frontendu Vue.

Panel administracyjny rozwijany jest w ramach aplikacji Laravel,
a interfejs użytkownika stanowi aplikacja Flutter.

## Przydatne polecenia Docker

Polecenia wykonuj z katalogu repozytorium backendu
zawierającego `compose.yaml`.

### Uruchomienie usług

```bash
./vendor/bin/sail up -d
```

### Zatrzymanie usług

```bash
./vendor/bin/sail down
```

### Stan kontenerów

```bash
./vendor/bin/sail ps
```

### Logi wszystkich usług

```bash
./vendor/bin/sail logs -f
```

### Logi backendu

```bash
./vendor/bin/sail logs -f laravel.test
```

### Logi PostgreSQL

```bash
./vendor/bin/sail logs -f pgsql
```

### Wejście do kontenera backendu

```bash
./vendor/bin/sail shell
```

### Lista komend Artisan

```bash
./vendor/bin/sail artisan list
```

### Migracje bazy danych

```bash
./vendor/bin/sail artisan migrate
```

### Czyszczenie cache konfiguracji

```bash
./vendor/bin/sail artisan config:clear
```

### Czyszczenie pamięci podręcznej aplikacji

```bash
./vendor/bin/sail artisan optimize:clear
```

Standardowe zatrzymanie środowiska nie usuwa nazwanych
wolumenów Docker.

Nie dodawaj opcji `-v` do polecenia `docker compose down`,
jeżeli chcesz zachować dane przechowywane w PostgreSQL.

## Konfiguracja

Pliki `.env` nie powinny trafiać do repozytorium.

Udostępniamy wyłącznie przykładową konfigurację
pozbawioną rzeczywistych danych dostępowych.

| Zmienna | Przeznaczenie |
|---|---|
| `APP_NAME` | Nazwa aplikacji Laravel |
| `APP_ENV` | Środowisko działania |
| `APP_KEY` | Klucz aplikacji Laravel |
| `APP_DEBUG` | Szczegółowe komunikaty błędów |
| `APP_URL` | Bazowy adres aplikacji Laravel |
| `APP_PORT` | Port HTTP udostępniany przez Docker |
| `DB_CONNECTION` | Rodzaj połączenia z bazą |
| `DB_HOST` | Nazwa usługi bazy danych |
| `DB_PORT` | Wewnętrzny port PostgreSQL |
| `DB_DATABASE` | Nazwa bazy danych |
| `DB_USERNAME` | Nazwa użytkownika bazy |
| `DB_PASSWORD` | Hasło użytkownika bazy |
| `FORWARD_DB_PORT` | Port PostgreSQL udostępniony na komputerze |
| `API_BASE_URL` | Planowana konfiguracja adresu API we Flutterze |

### Usługi mapowe

Konfiguracja routingu, geokodowania i map zostanie
uzupełniona po wyborze dostawców i implementacji integracji.

Proponowane nazwy ustawień backendu:

```dotenv
ROUTING_BASE_URL=
ROUTING_API_KEY=
GEOCODING_BASE_URL=
GEOCODING_API_KEY=
```

Zmienne wymagają obsługi w konfiguracji i kodzie Laravel.

Nie każdy dostawca wymaga klucza API.

Prywatne klucze usług przechowujemy po stronie backendu.

Parametry przekazywane do aplikacji Flutter przez `--dart-define`
nie powinny zawierać sekretów.

## Testy i jakość kodu

### Backend — Laravel i Filament

Z katalogu repozytorium backendu:

```bash
./vendor/bin/sail artisan test
./vendor/bin/sail pint --test
```

Walidacja kontraktu OpenAPI:

```bash
npx --yes @redocly/cli lint docs/openapi.yaml
```

Weryfikacja budowania obrazu Docker:

```bash
docker build -t milesaway-api:ci .
```

Testy korzystające z bazy danych wykorzystują oddzielną
bazę testową `testing`.

Nie uruchamiaj testów czyszczących dane na bazie produkcyjnej
ani bazie zawierającej ważne dane deweloperskie.

### Aplikacja mobilna — Flutter

Z katalogu `mobile/`:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
```

Automatyczne formatowanie kodu:

```bash
dart format lib test
```

Po poprawnym zbudowaniu aplikacji plik APK znajduje się w:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Po wdrożeniu testów integracyjnych w katalogu
`integration_test/` będzie można uruchomić je na emulatorze
lub urządzeniu:

```bash
flutter test integration_test
```

## GitHub Actions

Oba repozytoria wykorzystują GitHub Actions
do automatycznej kontroli jakości.

### Flutter CI

Konfiguracja:

[.github/workflows/flutter-ci.yml](.github/workflows/flutter-ci.yml)

Workflow wykonuje:

1. Pobranie kodu źródłowego.
2. Przygotowanie Flutter SDK 3.47.9.
3. Instalację zależności.
4. Kontrolę formatowania Dart.
5. Analizę statyczną Flutter.
6. Testy aplikacji.
7. Budowanie debug APK.
8. Publikację APK jako artefaktu.

Artefakt APK przechowywany jest przez 7 dni.

Wyniki workflow:

[GitHub Actions — Flutter](https://github.com/Amadeuszzyla/MilesAway/actions)

### Backend CI

Konfiguracja:

[.github/workflows/ci.yml](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/blob/main/.github/workflows/ci.yml)

Workflow wykonuje:

- kontrolę formatowania PHP przez Laravel Pint,
- migracje testowej bazy danych,
- testy PHPUnit,
- walidację kontraktu OpenAPI,
- budowanie obrazu Docker.

Wyniki workflow:

[GitHub Actions — Backend](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/actions)

### Sprawozdanie LaTeX

W ramach PR-7 przygotowywana jest automatyczna kompilacja
sprawozdania projektu do formatu PDF.

Źródła dokumentu znajdują się w repozytorium backendu,
w katalogu `docs/report/`.

Przed wysłaniem pull requesta należy uruchomić kontrole
właściwe dla zmienianej części projektu.

## Dokumentacja

| Dokument | Przeznaczenie |
|---|---|
| [Zasady współpracy](CONTRIBUTING.md) | Organizacja pracy, Git i pull requesty |
| [README backendu](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api#readme) | Konfiguracja Laravel i Docker |
| [Instrukcja uruchomienia](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/blob/main/docs/SETUP.md) | Uruchomienie obu repozytoriów |
| [Dokumentacja OpenAPI](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/blob/main/docs/openapi.yaml) | Kontrakt REST API |
| [Sprawozdanie](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/tree/main/docs/report) | Źródła dokumentu LaTeX |
| [Issues aplikacji mobilnej](https://github.com/Amadeuszzyla/MilesAway/issues) | Zadania Flutter |
| [Issues backendu](https://github.com/AdrianJurak/MilesAway_Travel_Journal_Api/issues) | Zadania backendu i dokumentacji |

Zmiany API, konfiguracji i reguł biznesowych powinny być
dokumentowane w tym samym pull requeście co implementacja.

## Zakres i ograniczenia

Projekt nie zakłada:

- nawigacji GPS,
- śledzenia lokalizacji w czasie rzeczywistym,
- idealnego odtwarzania faktycznie przebytej drogi,
- wyznaczania tras kolejowych po torach.

Trasy mają być wiarygodne i zgodne z wybranym środkiem transportu.

Zdjęcia, osobne wpisy wspomnień, obserwowanie użytkowników,
polubienia, powiadomienia i planowanie przyszłych wyjazdów
mogą zostać dodane jako rozszerzenia po realizacji
podstawowych wymagań.

## Zespół

| Osoba | Konto GitHub | Odpowiedzialność |
|---|---|---|
| Amadeusz Żyła | [@Amadeuszzyla](https://github.com/Amadeuszzyla) | Aplikacja mobilna, dokumentacja, konfiguracja i utrzymanie serwera VPS |
| Adrian Jurak | [@AdrianJurak](https://github.com/AdrianJurak) | Backend i API |
| Kyril Ryab | [@KirilRyab](https://github.com/KirilRyab) | Aplikacja mobilna |

## Licencja

- Wykorzystane biblioteki, dane geograficzne i usługi zewnętrzne podlegają własnym licencjom oraz warunkom użytkowania.
- W aplikacji należy zachować wymagane informacje o autorstwie i źródłach danych.
