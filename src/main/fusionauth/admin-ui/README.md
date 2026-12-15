# FusionAuth admin UI overlay

The files under `web` are FusionAuth's admin UI files, changed to look like the account app. The Docker image of the
customer instances copies them over the files that FusionAuth ships.

## Copyright

The files under `web` are copyright FusionAuth, All Rights Reserved. The MIT license of this repository does not
cover them.

These files under `web` are not FusionAuth's:

| File                                        | Whose                                                  |
|---------------------------------------------|--------------------------------------------------------|
| `static/fonts/Inter-*.woff2`                | The Inter Project Authors, SIL Open Font License 1.1   |
| `static/images/rotating-pattern.svg`        | This project                                           |
| `static/js/ui/ChartTheme.js`                | This project                                           |
| `static/js/ui/CopyId.js`                    | This project                                           |
| `static/js/ui/RowLink.js`                   | This project                                           |
| `static/js/ui/SlideOpen.js`                 | This project                                           |

`static/css/entrypoints/fusionauth-admin.css` is built from FusionAuth's stylesheet and `src/main/tailwind/admin.css`.

## Files

| File             | What it is                                                                     |
|------------------|--------------------------------------------------------------------------------|
| `web`            | The overlay. `collect.sh` writes it, so do not edit it by hand                 |
| `CHANGES.md`     | What the overlay changes and why, with FusionAuth's bugs listed first          |
| `VERSION`        | The FusionAuth version the overlay is made for                                 |
| `Dockerfile`     | The image: stock FusionAuth of `VERSION`, with `web` copied over it            |
| `kickstart.json` | Creates the local admin and test users in `.fusionauth`. Not in the image      |
| `setup.sh`       | Fills `.fusionauth` with stock FusionAuth plus the overlay                     |
| `collect.sh`     | Copies the changes made in `.fusionauth` into the overlay                      |
| `upgrade.sh`     | Moves the overlay to another FusionAuth version                                |
| `tag.sh`         | Prints the tag of the image                                                    |

The project README says how to use them.
