# pebble

Монорепо приложений для Pebble. Окружение собирается через [devenv](https://devenv.sh) поверх [pebble.nix](https://github.com/pebble-dev/pebble.nix).

## Окружение

```sh
devenv shell
pebble sdk install 4.33.1   # один раз, ставится в ~/Library/Application Support/Pebble SDK
```

SDK 4.44 с `pebble-tool` 5.0.40 из pebble.nix не ставится, поэтому 4.33.1.

## Структура

```
apps/<name>/    отдельное приложение: package.json, wscript, src/c
devenv.nix      окружение и команды
```

## Команды

Внутри `devenv shell`, из любой папки репозитория:

```sh
new-app <name>                           # новое приложение в apps/<name>
app <name> build                         # сборка
app <name> install --emulator aplite     # запуск в эмуляторе
app <name> install --phone <ip>          # установка на часы через телефон
app <name> logs --phone <ip>             # логи с часов
```

`app <name> ...` — это `pebble ...`, запущенный в `apps/<name>`.

## CLion

```sh
compdb    # собирает compile_commands.json в корне из всех приложений
```

В CLion открыть корень репозитория как проект по `compile_commands.json`. После добавления файлов или приложений запустить `compdb` заново.

## Приложения

- `hello` — болванка: окно с текстом и обработчиками кнопок, только под aplite (Pebble Steel).
