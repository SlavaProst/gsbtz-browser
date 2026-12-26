# LegsBreaker

![LegsBreaker](<assets/Logo LegsBreaker.png>)

**LegsBreaker** — персональный браузер на базе Chromium 158 в эстетике русскоязычного интернета 1998–2006: Win98/IE6-оформление, Tahoma, родные цвета и стартовая страница [gsbtz.site](https://gsbtz.site).

Браузер разрабатывается для **[GSBTZ OS](https://github.com/fnafmare/GSBTZ_OS)** — флагманской операционной системы на базе Debian с KDE Plasma от корпорации GSBTZ Production.

## Возможности

- Оформление в стиле Windows 98 / Internet Explorer 6: цвета, рамки, кнопки, вкладки, меню и системные элементы.
- Полный ребрендинг пользовательских строк и интерфейса: `Chromium` → `LegsBreaker`, `Chrome` → `LegsBreaker`.
- Собственные иконки, логотипы и брендинг приложения.
- Оформленные страницы `chrome://`, новые вкладки, страницы ошибок и встроенный WebUI.
- Стартовая страница закреплена на `https://gsbtz.site/` — пользователь не может изменить её через настройки.
- Небольшой шанс (5%) скрытого перехода на `https://gsbtz.site/` при переходе по внешней ссылке.
- Без звуков и всплывающих окон.
- Готовая сборка для Debian-семейства в формате `.deb` и портативный `AppImage`.

> Техническая основа — Chromium `158.0.8127.88`. Атрибуция и лицензии Chromium Authors сохранены; `Chrome/158.0.0.0` в User-Agent оставлен намеренно для совместимости с сайтами.

## Сборка и установка

Репозиторий хранит патчи, скрипты и материалы, но не хранит исходники Chromium и результаты сборки (см. `.gitignore`).

### Готовая сборка

Release-сборка собирается из upstream Chromium `158.0.8127.88` с патчами из `gsbtz-browser-patches/patches`.

После сборки пакет создаётся командой:

```bash
bash scripts/build-deb.sh
```

Результат:

```text
dist/legsbreaker_158.0.8127.88_amd64.deb
```

Установка на Debian/Ubuntu:

```bash
sudo apt install ./dist/legsbreaker_158.0.8127.88_amd64.deb
```

Запуск:

```bash
legsbreaker
```

Профиль браузера по умолчанию: `~/.config/legsbreaker`.

### AppImage

AppImage собирается из готового `.deb` (исходники Chromium не требуются):

```bash
bash scripts/build-appimage.sh
```

Результат: `dist/LegsBreaker-158.0.8127.88-x86_64.AppImage`.

Запуск без установки:

```bash
chmod +x dist/LegsBreaker-158.0.8127.88-x86_64.AppImage
./dist/LegsBreaker-158.0.8127.88-x86_64.AppImage
```

Если в системе не установлен FUSE: `APPIMAGE_EXTRACT_AND_RUN=1 ./dist/LegsBreaker-158.0.8127.88-x86_64.AppImage`.


### Сборка из исходников

1. Получите исходники Chromium `158.0.8127.88` (ветка `gsbtz-158`).
2. Примените патчи из `gsbtz-browser-patches/patches` (например, через `git am`).
3. Сгенерируйте release-конфигурацию и соберите `chrome`:

```bash
gn gen out/Release --args='
  is_debug = false
  is_component_build = false
  symbol_level = 0
  blink_symbol_level = 0
  dcheck_always_on = false
  is_official_build = false
  chrome_pgo_phase = 0
  treat_warnings_as_errors = false
  proprietary_codecs = true
  ffmpeg_branding = "Chrome"
  optimize_webui = true
  use_lld = true
  cc_wrapper = "env CCACHE_SLOPPINESS=time_macros ccache"
'
autoninja -j 4 -C out/Release chrome
```

4. Проверьте release-бинарник:

```bash
bash scripts/verify-release.sh
```

5. Соберите `.deb`:

```bash
bash scripts/build-deb.sh
```

## Структура репозитория

| Путь | Назначение |
| --- | --- |
| `gsbtz-browser-patches/patches/` | Серия патчей к Chromium 158 (`colors`, `shape`, `icons`, `branding`, `ntp`, `webui`, `errors`, `rebrand-strings`, `rebrand-chrome`, `startup-prep`, `redirect`, `startup`) |
| `scripts/build-deb.sh` | Сборка `.deb` для Debian-семейства (launcher, desktop-запись, иконки, manpage, метаданные) |
| `scripts/build-appimage.sh` | Сборка портативного `AppImage` из готового `.deb` |
| `scripts/verify-release.sh` | Проверка release-бинарника: версия, зависимости, ресурсы, стартовая страница |
| `assets/` | Логотипы LegsBreaker и GSBTZ |
| `reference-site/` | Референс оформления сайта gsbtz.site |
| `notes/` | Заметки по стилю и оформлению |
| `PKGBUILD.arch.chromium` | Arch-пакет для локальной разработки |
| `chromium-158-revert-gn-check-includes.patch` | Вспомогательная правка для сборки |

## Связанные проекты

- **[GSBTZ OS](https://github.com/fnafmare/GSBTZ_OS)** — операционная система на базе Debian с KDE Plasma, для которой разрабатывается браузер.
- **[gsbtz.site](https://gsbtz.site)** — сайт проекта.

## Лицензия и благодарности

LegsBreaker основан на открытом исходном коде проекта Chromium (<https://www.chromium.org/>). Используемые части Chromium распространяются по лицензии BSD-style; копирайты Chromium Authors сохраняются в исходниках и пакете.

© GSBTZ Production.
