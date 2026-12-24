# Keystone Kapers - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Keystone Kapers** (Activision / Pony Canyon, 1984) for the MSX, a 16 KB cartridge that takes the BIOS's place.

- **100 %** of the binary explained: 5,590 bytes of code and 10,794 of named data; not one byte unassigned.
- **52.2 %** of the instructions commented, 332 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole building, with the hazards of each level: [THE BUILDING](docs/THE-BUILDING.md). All the hazards, played: [THE HAZARDS](docs/THE-HAZARDS.md).
- The two traps for copies, the robber who will not be cornered and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/KeystoneKapers-disassembly/>
(in Spanish: <https://antxiko.github.io/KeystoneKapers-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `keystonekapers.rom` (sha1 `fb4724b8...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
