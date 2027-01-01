# Kauzbox: writing one C64 program

Ten separate PRGs, one server, one room code. Every PRG = kernel + Kauzbau intro + lobby (QR, room code, players) + the program. Target: C64 Ultimate / Ultimate 64, PAL,
48 MHz, badline stalls off, 16 MB REU, SID 1 `$D400` (left), SID 2 `$D420` (right). No KERNAL, no BASIC, `$01=$35`. All on-screen text is German, capitals only.

## Files of one program (key = e.g. `ratten`)
| File | Content |
|---|---|
| `apps/<key>/<key>.s` | the program (ca65; `.include` more files from the same folder; `gen.py` in the folder runs first and may write tables/binaries there) |
| `server/apps/<key>.js` | optional server side |
| `server/public/apps/<key>.js` | phone page (ES module) |
| `tests/<key>.test.js` | end-to-end test, about a minute at most |

One program never edits the files of another; shared parts are `kernel/`, `tools/`, `emu/`, `server/server.js`, `server/public/*.js|css`.

## Build, run, look
    python3 tools/build.py <key>          -> dist/<key>.prg, dist/<key>.lbl, prints memory use
    tools/lb.sh apps/<key>/<key>.s        rewrites out-of-range branches to jeq/jne/...
    python3 tools/shot.py out.png dist/<key>.prg 600 200,300,400,599 -i input.txt    offline run + contact sheet (runs as fast as possible)
    emulator options: see the option list in main() of emu/u64.c. Useful: -prof dist/<key>.lbl (cycles per label, label `idle` = kernel wait loop), -sid log.txt, -w out.wav, -m addr:len@frame, -m reu:addr:len@frame, -poke f:addr=val, -reufast (measured real C64U DMA speed; default is a pessimistic 1 byte/us)
    tools/e2e.js: real server + emulator in real time + test phones, see comment in the file and apps/test/test.s
Input file: `frame token+token` lines held until the next line: up down left right fire, key:NAME, none. Frame 100 `fire` skips the intro, a second fire (after the first was released, e.g. frame 150) starts the program from the lobby. A phone pressing fire starts it, too.

## Memory
| Range | Use |
|---|---|
| `$02-$1F` | kernel zero page. `$18-$1F` is free once the program runs |
| `$20-$FF` | yours (segment ZEROPAGE) |
| `$0200-$07FF` | yours (segment LOWBSS, not initialised) |
| `$0801-$7FFF` | your code and data (segments CODE, RODATA, DATA, PAGED = page aligned). Everything up to `$7FFF` is loaded with the PRG |
| `$8000-$AFFF` | segment INTRO: intro, lobby, jingle and your gag. **Free RAM after `app_start`** (segment BSS starts at `$8000`, not initialised) |
| `$B000-$CFFF` | free RAM after start |
| `$D000-$DFFF` | I/O |
| `$E000-$FFFF` | kernel, font at `$E000` (1 KB, 128 characters) |
| REU `$000000-$FDFFFF` | yours. Not cleared. Banks `$FE`/`$FF` belong to the kernel |

VIC banks: bank 1 (`$4000`) and bank 3 (`$C000`) see only RAM. In bank 0 and 2 the VIC sees the character ROM at `$1000`/`$9000`. In bank 3 the kernel font is usable directly: screen `$CC00`, `$D018=$38` is set by the lobby and still set when the program starts, screen is blanked (`$D011=$0B`), sprites off, SIDs silent, IRQ = frame counter only.
Double-buffered bitmaps that work: bitmap `$6000` + screen `$4000` or `$5C00` (bank 1) and bitmap `$A000` + screen `$8000` (bank 2). If graphics must live where code was loaded, copy or DMA first (keep a copy in the REU).

## Kernel (kauz.inc)
| Call | Effect (all clobber A,X,Y) |
|---|---|
| `k_frame` | wait for next frame; while waiting it runs the network; then reads input. Call once per frame/loop from main. If you are late it returns at once |
| `k_wait` | same without network |
| `k_pump` | runs the network a few steps, for long computations (call it a few times per frame) |
| `k_joy` `k_new` | held / newly pressed: 1 up 2 down 4 left 8 right 16 fire 32 space. Joystick 2 or WASD + J |
| `k_key` | newly pressed key: 1 up 2 down 3 left 4 right 5 RETURN 6 DEL 7 F1 8 F3 9 F5 10 F7, else screen code or `$80` (`cmp #'A'\|$80`). `k_keymode`=1: keys do not act as joystick |
| `k_frm` | frame counter (IRQ) |
| `k_irqv` | IRQ vector, A/X/Y already saved. End your handler with `jmp k_irqdef` (counts a frame) or `jmp k_irqx`. IRQ handlers must not touch `$DF00-$DF1F` (REU, network) |
| Ultimate Audio | `$DF20-$DFFF`, 7 voices, 8/16 bit PCM straight from the REU, off by default in the menu. Only Sidify uses it: detection, rate measurement, ring buffers and the 4 bit codec are in `apps/sidify/hifi.s`. Emulator: `-ua` |
| `k_fetch` `k_stash` `k_swap` | REU DMA: `k_c` C64 address, `k_r` 24 bit REU address, `k_n` length (0 = 64 KB). Macros `LDW k_c,adr`, `REUA $012345`. For speed write `$DF02..` yourself |
| `k_print` | macro `PRINT row,col,colour,text`; text = screen codes, end `$FF`. Screen page in `k_scrp`. `k_putc` A char, X row, Y col, colour `k_col`. `k_cls` clear, colour `k_col`. `k_at` X row, Y col -> `k_d` |
| `k_bmprint` | X row, Y col, `k_s` text into the hires bitmap at page `k_bmp` (no colours) |
| `k_dec` | A low, X high -> `k_num` 5 digits + `$FF`, `k_s` points to it |
| `k_rnd` | random A, seed `k_seed` (2) |
| `k_sidoff` | silence |
| `k_exit` | back to the lobby (the user can always hold RUN/STOP for half a second) |

Characters: `.byte "TEXT"` is mapped to screen codes (ASCII-32). Umlauts: `[`=Ä `\`=Ö `]`=Ü, `&`=É. 64-79 = 2x2 quadrant blocks (+1 top left, +2 top right, +4 bottom left, +8 bottom right), 80-85 frame, 86-89 arrows up/down/left/right, 90 person, 91 note, 92 dot, 93 ring, 94 face, 95 pointer, 96-103 bars from the bottom (1-8 lines), 104-111 bars from the left, 112-119 dither light to dark. Glyphs are 4 pixels wide, so they also work in multicolour.

Speed switch is done by the boot code; `k_hz` = 48. About 900,000 cycles per frame, but every `$D000-$DFFF` access costs a full microsecond (48 cycles). REU DMA halts the CPU, 1-4 bytes per microsecond.

## Room and network
`k_net` = 0 none, 1 connecting, 2 in the room. **Every program must be complete and fun without a server** (joystick only), phones add to it.
| | |
|---|---|
| `k_np` | 16 bytes: phone present. `k_pcol` its colour, `k_pname` 16 x 8 characters (0 padded) |
| `k_pj` | 16 bytes joystick bits per phone. `k_players` once per frame -> `k_pnew` (newly pressed) |
| `k_evget` | C=1: `k_ev` = slot, kind, length, data (<=64 bytes). Loop until C=0 every frame |
| `k_send` | A kind, X slot (255 = all), Y length (<=200), data already in `k_sbuf+2`. C=1: not sent, try later |
| `k_asset` | request a file: `k_s` name (screen codes, `$FF`), `k_r` destination in the REU. Then `k_ast`: 1 running, 2 done (`k_alen` 3 bytes), `$80` failed. `k_apos` = received so far. About 25-40 KB/s. One at a time |
Event kind 250 = a phone uploaded a file, data = kind name. File name `UPLOAD:<KIND>` fetches the latest upload without any server code.

Server module (`module.exports = {...}`, all optional): `async asset(api, name)` -> Buffer or null (name is ASCII capitals), `onEvent(api, slot, kind, data, raw)` (return true = handled, do not forward), `onC64(api, slot, kind, data)` (return true = do not forward to phones), `onUpload(api, kind, {buf, slot, meta})` (may change `buf`; return a German string to reject), `onApp`, `onJoin(api, slot)`, `onLeave`. `api.event(slot, kind, bytes)` -> C64 (<=64 bytes), `api.phone(slot|255, kind, data)` -> phones (any JSON), `api.room.state` = your object, reset when the program starts, `api.dataDir`, `api.enc(text, n)` -> screen codes. All phone input is untrusted: check lengths and ranges.

Phone page: `export default function mount(el, api) { ...; return { onEvent(kind, data), destroy() } }`. `api.joy(bits)`, `api.send(kind, bytes)`, `await api.upload(kind, bytes, meta)`, `api.me` (slot, color, name). Helpers in `/kauz.js`: `h()`, `gamepad(api,{fire,fire2})`, `photoButton`, `audioButton`, `recorder` (null without HTTPS), `C64` palette, `buzz`. Use the classes of `kauz.css` (reihe, spalte, pad, haupt, meldung, liste), German text, one-hand portrait use, no external resources.

## Program skeleton
    .include "kauz.inc"
    .segment "INTRO"
    app_name: .byte "RATTENF[NGER",$ff
    app_help: .byte "ERSTE ZEILE",$fe,"ZWEITE ZEILE",$ff     ; at most 2 lines of 38
    app_id:   .byte 1
    app_gag:  ...          ; about 2.6 KB of space
    .segment "CODE"
    app_start: ...

`app_gag` is the program's own joke in the Kauzbau intro. It is called once per frame during the whole intro with `ig_phase` (0 eyes open, 1 logo types, 2 PRAESENTIERT, 3 gag time) and `ig_t` (frames in this phase, stops at 255). Keep phases 0-2 as they are, except small additions; the joke is phase 3: return C=1 when finished, at most 5 s. Screen `$CC00` (row 15 col 12 "KAUZBAU STUDIOS" yellow, row 17 col 14 "PRÄSENTIERT" cyan), sprites 0/1 = eyes (pointers `$CFF8/9`: 0 open, 1, 2, 3 closed, multicolour, `$D000-$D003`), free sprites 2-7 with data at `$C100-$C7FF`, sound with `jsr au_sfx` (A effect 0-13, X pan; 8 click, 9 whoosh, 12 thunder). Do not touch the IRQ or call k_frame there.
