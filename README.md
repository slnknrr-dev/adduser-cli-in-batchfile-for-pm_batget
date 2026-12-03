# adduser

adduser for Windows: Debian-style account creation with questions and defaults.

| field | value |
|---|---|
| kind | cli |
| version | 0.1.1 |
| category | users |
| bin | `adduser` |
| depends | [acct][] [argp][] |
| license | MIT |

`adduser` creates an account the Debian way: asks for the full name and other fields, picks defaults, creates the profile and adds the user to groups. `adduser user group` adds an existing user to a group; `adduser --group name` creates a group.

A package of [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin), a Unix-like userland for Windows written in batch.

## Install

```bat
batget install adduser
```

## Status

Works. The code follows the second banix calling convention; output and exit codes match the first version. Every command also comes as one `.bat` file in the release.

## License

MIT, see [LICENSE.md](LICENSE.md). По-русски: [README_RU.md](README_RU.md).

[acct]: https://github.com/slnknrr-dev/acct-lib-in-batchfile-for-pm_batget
[argp]: https://github.com/slnknrr-dev/argp-lib-in-batchfile-for-pm_batget
