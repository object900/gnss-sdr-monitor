# gnss-sdr-monitor - Rozwiązanie błędu libpthread

## Problem
```
./gnss-sdr-monitor: symbol lookup error: /snap/core20/current/lib/x86_64-linux-gnu/libpthread.so.0: 
undefined symbol: __libc_pthread_init, version GLIBC_PRIVATE
```

### Przyczyna
Błąd wynika z niedopasowania bibliotek glibc:
- **System:** glibc 2.39
- **VS Code snap (core20):** glibc 2.31 (starsza)

VS Code snap wprowadza jego stare biblioteki do zmiennych środowiskowych, powodując konflikt wersji.

## Rozwiązanie

### 1. Przebuduj monitor w czystym środowisku (już wykonane)

⚠️ **WAŻNE:** Build MUSI być wykonany **poza VS Code snap'em** (z terminala niezależnego od IDE)

```bash
# Otwórz terminal POZA VS Code (Ctrl+Alt+T lub inny terminal)
# NIE używaj terminala wbudowanego w VS Code!

cd gnss-sdr-monitor
rm -rf build
mkdir -p build && cd build

# Czyść snap environment i builduj z system libraries:
env -i HOME=$HOME USER=$USER PATH=/usr/bin:/usr/local/bin \
  cmake .. && make -j$(nproc)
```

**Lub prościej** - po prostu uruchom zwykły terminal poza VS Code i tam builduj standardowo:
```bash
cd gnss-sdr-monitor
rm -rf build
mkdir build && cd build
cmake ..
make -j$(nproc)
```

Klucz: **Terminal poza VS Code snap'em** = system libraries, bez conflictów!

### 2. Uruchamiaj używając wrapper script'u
```bash
./run-monitor.sh
```

Lub z GUI (jeśli masz X11 server):
```bash
DISPLAY=:0 ./run-monitor.sh
```

### 3. Opis script'u `run-monitor.sh`

Script czyści wszystkie zmienne środowiskowe i ustawia tylko niezbędne:
- Usuwa all snap-related paths z `LD_LIBRARY_PATH`
- Preservuje `HOME`, `USER`, `DISPLAY`
- Używa system libraries zamiast snap libraries

## Weryfikacja

Przebudowana binarnika **nie ma** błędu libpthread:
- ✅ Monitor uruchamia się bez `__libc_pthread_init` błędu
- ✅ Łączy się prawidłowo z GNSS-SDR gdy jest uruchomiony
- ⚠️  Wymaga X11 server'a do wyświetlenia GUI (lub Wayland z odpowiednim QT_QPA_PLATFORM)

## Alternatywy

Jeśli nie masz dostępu do X11:
```bash
QT_QPA_PLATFORM=offscreen ./run-monitor.sh
```

Lub uruchom terminal poza VS Code snap'em (otwarty terminal poza IDE).

## Techniczne szczegóły

Snap environment ustawia:
```bash
GTK_PATH=/snap/code/238/usr/lib/x86_64-linux-gnu/gtk-3.0
LOCPATH=/snap/code/238/usr/lib/locale
# ... i wiele innych
```

Wrapper script anuluje to przy użyciu `exec -c env -i` i rekonstruuje minimalne środowisko.
