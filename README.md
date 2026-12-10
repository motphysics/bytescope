# Bytescope

**An in-browser binary autopsy.** Drop in any file and it renders the bytes as a
Hilbert-curve map, traces Shannon entropy across the file, identifies the format
from magic bytes, carves out embedded and appended payloads, parses PE / ELF /
ZIP / PDF structure, and pulls strings and indicators — without the file ever
leaving the tab.

One HTML file. No build step, no dependencies, no backend.

![Bytescope](og.png)

## Deploy it

```bash
git init && git add -A && git commit -m "Bytescope"
gh repo create bytescope --public --source=. --push
```

Then turn on Pages: **Settings → Pages → Source: deploy from branch → `main` / root.**
Your link is `https://<you>.github.io/bytescope/`.

One last step — the social card needs an absolute URL, so point the meta tags at
your own:

```bash
./setup.sh https://<you>.github.io/bytescope
git commit -am "set site url" && git push
```

Without that, the link still works; X just shows a plain card instead of the image.

## What it actually does

| Panel | What you get |
|---|---|
| Byte map | Every byte placed on a Hilbert curve, coloured by class, entropy or value. Neighbouring bytes stay neighbours on screen, so each kind of data grows its own texture. |
| Entropy profile | A 256-byte window stepped across the file. The dashed line at 7.2 bits/byte is where compressed, packed and encrypted data live. PE section starts and appended-data seams are marked. |
| Histogram | Frequency of all 256 byte values, coloured by class, square-root scaled. |
| Strings & indicators | URLs, IPv4, onion addresses, registry keys, UNC and Windows paths, JWTs, AWS/GitHub/Slack tokens, wallet addresses, private keys, long base64 runs — plus capability clustering from API names. |
| Findings | Ranked, with the reasoning spelled out rather than a score. |
| Embedded & appended | Every format signature past offset 0, and anything living after the container's declared end. |
| Structure | PE headers and per-section entropy and flags; ELF headers; ZIP central directory; PDF action and JavaScript counts. |
| Digests | SHA-256 and SHA-1 via WebCrypto, with a VirusTotal link by hash. The hash travels; the file does not. |

### The things it is actually good at

- **Polyglots and appended payloads.** A ZIP glued after a PNG's `IEND` chunk
  still opens as both files. Bytescope finds the seam, carves the archive, and
  lists what is inside it — including the fact that the archive's own offsets
  disagree with where it sits in the file.
- **Packers.** UPX and friends leave a signature in section names, in a section
  with no raw data but megabytes of virtual size, and in an entropy wall.
- **Trojan Source.** Bidirectional overrides and zero-width characters that make
  source code read one way to a human and another way to a compiler
  ([CVE-2021-42574](https://nvd.nist.gov/vuln/detail/CVE-2021-42574)), plus
  mixed-script homoglyphs.
- **Archive tricks.** Zip Slip path traversal, double extensions, VBA macro
  projects, decompression ratios that look like bombs.

Five built-in specimens are generated in the browser so there is something real
to look at on load. Deep-link straight to one with
`#polyglot`, `#packed`, `#crypto`, `#dropper` or `#source`.

## Privacy

Files are read with `FileReader` and analysed in the tab. There is no `fetch`,
no `XMLHttpRequest`, no `WebSocket` and no beacon anywhere in `index.html` —
check for yourself:

```bash
grep -nE 'fetch\(|XMLHttpRequest|WebSocket|sendBeacon' index.html
```

The only outbound request the page makes is for its two fonts, and the only
other external link is the VirusTotal search you have to click. Drop the
`<link>` to Google Fonts and it runs fully offline, straight from `file://`.

## Limits

This is a triage aid, not a verdict machine. **High entropy is not malware** —
every compressed file on your disk reads above 7.2. Section names are forged
routinely. Timestamps mean nothing. It parses enough of each format to be
useful and not a byte more, so a deliberately malformed file can walk past it.
For anything that matters, open the file somewhere it cannot hurt you.

## Licence

MIT.
