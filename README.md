# lnx-printer

Focused terminal diagnostics and one-shot printer setup/fix tool for **Arch-based Linux distributions** (`pacman`, `paru`, `yay`).

Built with zero external Python dependencies (stdlib only) to diagnose known driver/backend pitfalls and apply the exact verified fix without running unnecessary steps.

## Supported Models

| Slug | Model | USB ID | Status | What It Fixes |
| --- | --- | --- | --- | --- |
| `canon-e414` | Canon PIXMA E414 (E410 series) | `04a9:181e` | Supported | Black-striped Gutenprint prints, silent `cnijfilter2` / `cnijbe2` jobs, missing `libxml2.so.2`, broken upstream Canon 404 driver URL |

## Why Canon PIXMA E414 Fails on Arch Linux

If hardware photocopying works fine but printing from Linux produces black horizontal stripes across the entire A4 page or does nothing at all, the root causes are well-defined:

1. **Gutenprint incompatibility:** Using `E410-series` / `PIXMA-E414` via `rastertogutenprint.5.3` sends incompatible raster output, often printing black striped lines across the page.
2. **Wrong `cnijfilter2` generation:** AUR `cnijfilter2` (6.81) does not include `canone400.ppd` or `canone410.ppd`. Using `canone470.ppd` causes `tocnpwg` option warnings and silent no-output exits.
3. **Proprietary Canon backend bug:** Using `cnijbe2://` or `cnijusb://` marks jobs as completed without physically printing on E410/E414 units. A plain `usb://` URI is required.
4. **Upstream HTTP 404:** The original Canon `cnijfilter-e400series-4.10-1-deb.tar.gz` URL returns HTTP 404.
5. **Modern `libxml2` ABI change:** Canon's `cnijlgmon2` requires `libxml2.so.2`, provided on modern Arch/CachyOS systems by `libxml2-legacy`.
6. **Binary stripping in `makepkg`:** `options=('!strip' '!debug')` is required so 2013 prebuilt Canon binaries remain intact.

`lnx-printer canon-e414` checks all of these conditions, reports only what is actually broken, skips rebuilding if the driver is already healthy, configures a clean `Canon_E414` queue with `canone400.ppd` + plain `usb://`, and verifies Canon IVEC output offline (zero paper wasted).

## Requirements

- **OS:** Arch Linux or Arch-based distro (CachyOS, EndeavourOS, Manjaro, Garuda, etc.)
- **Architecture:** `x86_64` (Canon's prebuilt `4.10-1` `.deb` package is `amd64`)
- **Runtime:** Python 3.10+, `pacman`, `sudo`
- **Optional AUR helpers:** `paru` or `yay` (only required for `--with-pritingo`; core E414 fix works with `pacman` + `makepkg` alone)
- **Checked/installed automatically by `lnx-printer` when missing:**
  - Runtime packages: `cups`, `cups-filters`, `libcups`, `ghostscript`, `popt`, `libxml2`, `libxml2-legacy`, `usbutils`
  - Build tools (only if driver build is needed): `curl`, `binutils` (`ar`), `tar`, `libarchive` (`bsdtar`), `fakeroot`, `pacman` (`makepkg`)

## Installation

### Quick install (`install.sh`)

```bash
git clone [https://github.com/thelnxx/lnx-printer.git](https://github.com/thelnxx/lnx-printer.git)
cd lnx-printer
chmod +x lnx-printer install.sh
./install.sh
```

To uninstall:

```bash
./install.sh --uninstall
```

### Arch package (`PKGBUILD`)

```bash
makepkg -si
```

## Usage

Show tool info, detected package managers, and supported models:

```bash
lnx-printer
```

List supported models only:

```bash
lnx-printer list
```

Diagnose and fix Canon PIXMA E414 in one shot:

```bash
lnx-printer canon-e414
```

Diagnostic-only mode (exits `0` if healthy, `2` if issues are found):

```bash
lnx-printer canon-e414 --check
```

Optional extras:

```bash
# Install pritingo (fixes multi-page drops, guided duplex, auto-rotation) + SANE scanning
lnx-printer canon-e414 --with-pritingo --with-scan

# Send a 1-line A4 paper test after offline verification
lnx-printer canon-e414 --test-print

# Use a pre-downloaded driver archive (MD5 still enforced)
lnx-printer canon-e414 --archive ~/Downloads/cnijfilter-e400series-4.10-1-deb.tar.gz
```

## CLI Flags & Valid Values

| Flag | Type | Default | Valid Values / Description |
| --- | --- | --- | --- |
| `model` | `str \| None` | `None` | `None` (info + models), `list`, `canon-e414` |
| `--check` | `bool` | `False` | Inspect only; makes no system changes |
| `-y`, `--yes` | `bool` | `False` | Skip interactive `[Y/n]` confirmation prompt |
| `--queue` | `str` | `Canon_E414` | 1–64 chars matching `^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$` |
| `--uri` | `str \| None` | `None` | Explicit `usb://Canon/...` URI matching profile pattern |
| `--archive` | `Path \| None` | `None` | Local path to `cnijfilter-e400series-4.10-1-deb.tar.gz` |
| `--no-backup` | `bool` | `False` | Skip saving verified tarball to `~/.local/share/canon-driver-backup/` |
| `--test-print` | `bool` | `False` | Print a single-line A4 test page after verification |
| `--with-pritingo` | `bool` | `False` | Install `pritingo` from AUR via `paru` or `yay` |
| `--with-scan` | `bool` | `False` | Install `sane` via `pacman` |
| `--version` | `flag` | — | Show version and exit |

## Printing Tips for Canon PIXMA E414

- **Multi-page jobs:** Through CUPS, E410/E414 printers may print only page 1 and drop subsequent pages. Since `lnx-printer` installs `cnijfilter-e400series 4.10-1` beforehand, installing `pritingo` (`--with-pritingo`) resolves the dependency locally without hitting the 404 URL and sends each page as its own job.
- **Landscape pages:** Paper always feeds vertically into the rear tray, so landscape output appears rotated 90° along the long edge of A4. CUPS `pdftopdf` handles this automatically; ensure `Page Size: A4` and matching orientation are selected in LibreOffice/PDF viewers, or preview in `pritingo` (`P` key).
- **Offline `pstocanonij` note:** If you ever run `/usr/lib/cups/filter/pstocanonij` manually, always export `DEVICE_URI`; leaving it unset triggers a segmentation fault in Canon's 2013 binary. `lnx-printer`'s self-test handles this automatically.

## Security & Integrity

- Never runs `makepkg` as `root`; refuses execution if started with `sudo`.
- Uses `subprocess.run(..., shell=False)` exclusively and validates queue names and USB URIs with strict regex patterns.
- Parses system outputs under `LC_ALL=C` so localized systems (`tr_TR.UTF-8`, etc.) do not break status detection.
- Downloads driver archives strictly over `https://` (`--tlsv1.2 --proto-redir =https`) and verifies the exact upstream AUR MD5 digest (`0b8f335b6298561e67db957528f8ed34`) before extraction or packaging.
- Only removes conflicting queues linked to the matching printer serial/model; unrelated printers are never touched.

## Contributing New Models

1. Add a new `PrinterProfile` entry to `SUPPORTED_MODELS` in `lnx-printer`.
2. Add its slug to `README.md` under **Supported Models**.
3. Test both `--check` and clean setup on real hardware and open a Pull Request.

## License

Released under the [MIT License](LICENSE). Canon driver binaries remain subject to Canon's EULA (`LicenseRef-Canon_EULA`) and are not redistributed in this repository.

## AI-Assisted Development

This project (architecture, diagnostic logic, security hardening, and documentation) was developed with AI assistance and validated on real hardware (Acer Nitro V 16 AI running CachyOS Linux with Canon PIXMA E414).