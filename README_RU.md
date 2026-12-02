# adduser

adduser для Windows: создание учётной записи в стиле Debian, с вопросами и значениями по умолчанию.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.0 |
| category | users |
| bin | `adduser` |
| depends | [acct][] [argp][] |
| license | MIT |

`adduser` создаёт учётную запись как в Debian: спрашивает полное имя и другие поля, подставляет значения по умолчанию, создаёт профиль и добавляет пользователя в группы. `adduser user group` добавляет пользователя в группу; `adduser --group name` создаёт группу.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install adduser
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией. Каждая команда есть и одним файлом `.bat` в релизе.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
