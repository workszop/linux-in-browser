# API modelu językowego w terminalu (pilot edulab)

Prawdziwy Linux (Alpine) uruchamiany w karcie przeglądarki przez
[unkernel](https://github.com/pithings/unkernel), a w nim 9 kroków dla początkujących:
jak aplikacje rozmawiają z modelem językowym przez API. Nie trzeba znać Linuksa:
każde polecenie jest podane (przycisk „Wpisz za mnie”) i rozłożone na części.

1. Pierwsze pytanie (`curl … --json '{"model": …, "messages": [{"role": "user", "content": "…"}]}'`)
2. Zapisz odpowiedź (`> odpowiedz.json`)
3. Wyciągnij sam tekst (`jq -r '.choices[0].message.content'`)
4. Ile to kosztowało (`.usage`, tokeny)
5. Twoje pytanie (pole na stronie wstawia je do polecenia w miejsce `"content"`)
6. Nadaj modelowi rolę (wiadomość `system`)
7. Gdy coś pójdzie nie tak (bez klucza: 401, `error.message`)
8. Dane zamiast zdań (`response_format: json_object`)
9. Odpowiedź na żywo (`"stream": true`, `curl -N`)

Każde polecenie to jedna linia, a pytanie i cała treść zapytania (JSON) są widoczne w poleceniu.
Gdy krok ma kilka poleceń, łączy je `&&`, więc wystarcza jeden Enter.
Każdy krok jest sprawdzany w systemie (pliki w `/home/user`) albo w dzienniku gatewaya.

## Gateway LLM i Twój klucz (`http://llm.lab/v1`)

Gość wysyła zapytania na `$OPENAI_BASE_URL` (`http://llm.lab/v1`) z kluczem warsztatowym
`$OPENAI_API_KEY`. Odpowiada na nie gateway w stronie (własny backend sieciowy unkernel, bo
wbudowany `fetchRoutes` obsługuje tylko GET/HEAD): sprawdza klucz warsztatowy (401), model
(tylko `gpt-6-luna`), JSON i limit 40 zapytań na sesję (429), a potem wysyła zapytanie prosto
do `api.openai.com` z **kluczem OpenAI wklejonym przez osobę uczącą się**. Klucz jest
zapisany tylko w `localStorage` tej przeglądarki, terminal go nie widzi, a strona nie wysyła
go nigdzie poza OpenAI. Każde zapytanie jest płatne na koncie właściciela klucza.
Panel „Co widzi gateway” pokazuje każde zapytanie.

## Strona publiczna

GitHub Pages: workflow `.github/workflows/pages.yml` uruchamia `setup.sh` i publikuje
`index.html` razem z `vendor/` (repozytorium nie zawiera binarek).

## Uruchomienie

```bash
./setup.sh          # raz: pobiera unkernel, obraz Alpine (4 MB), xterm.js oraz statyczne curl i jq do vendor/
python3 serve.py    # http://localhost:8780/ (lokalnie)
```

`serve.py` jest potrzebny, bo unkernel czyta obraz systemu zapytaniami HTTP Range,
których `python3 -m http.server` nie obsługuje. Strona nie działa z `file://`.
Ćwiczenia wymagają internetu (zapytania do modelu); sam terminal startuje lokalnie.
Obraz Alpine ma tylko atrapę `curl` (instaluje prawdziwy przez apk z internetu) i nie ma `jq`,
dlatego strona przy starcie wgrywa do systemu statyczne binarki aarch64.

## Wymagania

Przeglądarka z WebAssembly JSPI: aktualny Chrome lub Edge (sprawdzone w Chrome 156).
Strona sama sprawdza obsługę i pokazuje komunikat, gdy jej brakuje.

## Wersje (przypięte w setup.sh)

- unkernel `0.3.0-261129-61519ce` (jądro + SDK; obraz Alpine z tego samego wydania, suma SHA-256 sprawdzana)
- @xterm/xterm `6.0.0`, @xterm/addon-fit `0.11.0`
- curl `8.23.0-1` (stunnel/static-curl, musl aarch64), jq `1.8.2` (linux-arm64)

Nowsza wersja unkernel wymaga obrazu z tego samego wydania (pole `abi` w `distros.json`).

## Kontrakt DOM (do testów automatycznych)

`<main id="app">` publikuje stan: `data-screen` (welcome / active / results),
`data-step`, `data-total`, `data-exercise`, `data-done`, `data-requests`, `data-verdict` (idle / wait / ok / bad),
`data-vm` (idle / booting / ready / error / unsupported), `data-lang`, `data-score`.
