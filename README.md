# KCB Psy – Psytrance Kick + Bass für die Akai Force

Kick (mit Click) und Rolling Bass aus **einer** Engine, samplegenau gekoppelt:
Der Kick-Tail endet exakt im Nulldurchgang, wo der erste Basston einsetzt, und
jeder Basston startet mit Phase-Reset bei 0 (steigende Flanke). Kick und Bass
überlappen nie, also keine Auslöschung.

Native VST2 für MPC OS, gebaut mit [open-mpc/mpc-vst-plugins](https://github.com/open-mpc/mpc-vst-plugins)
(gepinnt auf Commit `1af05b9`, derselbe Stand wie Rattler 1.1; Installation nach „VST2 Plugins" ab MPC OS 3.10.1).

## Force-Look (Version 1.1.0)

Große Schrift und große Bedienelemente, gut lesbar auf Armlänge, auf einer farbigen Seite mit eigenem
Farbschema: UV-Violett mit Neon-Mint – Verlauf, Lichtstrahlen, dunkle Felder hinter den Bedienelementen.
Statt einer vollen Seite mit 16 kleinen Reglern gibt es jetzt drei Seiten mit je zwei Reihen à vier großen
Bedienelementen (KICK, BASS, SETUP). Zweier-Schalter (Phase Lock, Oktave, Key Follow, Sync) sind zwei große
Felder und liegen nicht mehr auf den Q-Links (nur per Touch). Pattern und Tonart sind große Auswahlfelder.

Technik: `vst/force_look.py` (von Rattler 1.1 übernommen) läuft als `skin_post` von `gen_vst.py` und malt die
Bilder des Generators neu; die Zeilen `#@look`, `#@title`, `#@frame`, `#@text` in `layout.conf` sind Kommentare
für den Generator und werden von `force_look.py` gezeichnet. Parameter (Reihenfolge, UID `KCBp`) sind unverändert,
gespeicherte Projekte laden also weiter.

Samplegenaue Notenstarts liefert der Wrapper von open-mpc jetzt selbst (`"SAMPLE_ACCURATE": 1` in `vst/vst.json`,
hervorgegangen aus dem deltaFrames-Fund an der Force). Der eigene Patch `vst/wrap_fix.py` ist entfallen; der
Timing-Test `test/timing_test.c` prüft weiter, dass eine Note mit deltaFrames D bei Frame D erklingt.

Nach dem Installieren die Force einmal neu starten: MPC lädt einen geänderten Skin erst nach einem Neustart.

![Nahtstelle](docs/nahtstelle.png)

## Bedienung

- Plugin auf einen Track, dort **eine Note auf jede Viertel** (4-on-the-floor).
  Jede Note spielt Kick + Bass für diesen Beat.
- **Sync = Host** (Standard): Tempo kommt von der Force. **Intern**: Tempo-Regler.
- **Key Follow = An**: Die Tonhöhe der gespielten Note bestimmt die Tonart.
- **Phase Lock**
  - *Sweep*: Die Startfrequenz der Kick wird pro Beat minimal nachgestimmt (max. ±10 %),
    sodass die Kick genau beim Basseinsatz eine ganze Zahl Zyklen vollendet. Nahtloser Übergang.
  - *Cut*: Keine Nachstimmung, die Kick endet am letzten Nulldurchgang davor.
- **Gap**: bewusste Luft (ms) zwischen Kick-Ende und erstem Bass.

## Seiten und Q-Links

| Seite | Q-Links 1–4 (obere Reihe) | Q-Links 5–8 (untere Reihe) |
|---|---|---|
| KICK | Pitch, Sweep, Decay, Click | Drive, Kick Lvl, Gap, Tempo |
| BASS | Cutoff, Reso, Env Mod, Decay | Bass Lvl, Pattern, Tonart, – (Phase Lock nur Touch) |
| SETUP | – (Oktave, Key Follow, Sync, Phase Lock nur Touch) | Pattern, Tonart, Gap, Tempo |

![KICK](docs/skin_kick.png)
![BASS](docs/skin_bass.png)
![SETUP](docs/skin_setup.png)

## Aufbau

```
src/kcb_engine.c/.h   DSP (host-unabhängig, C99)
src/mpc_adapter.c     mpc_engine()-Adapter für wrapper/vst2_wrap.c
vst/vst.json          Port-Definition (Name, UID "KCBp", .so, Quellen)
vst/params.json       Parameter = VST-Index-Reihenfolge (nur anhängen, nie umsortieren!)
vst/layout.conf       Skin (Force-Shadow-Syntax + #@-Zeilen für den Force-Look, UV/Neon-Farbschema)
vst/force_look.py     Force-Look: malt den erzeugten Skin neu (skin_post)
vst/params.lock       Parameter-Reihenfolge, von gen_vst.py geprüft
vst/fonts/            DejaVu Sans Bold (freie Lizenz) für den Force-Look
vst/build.sh          ruft tools/build_port.sh auf
vst/test.sh           Wrapper-Hosttest (ASan/UBSan) + Timing-Test
test/kcb_test.c       Phasentest über 2304 Kombinationen + Demo-WAV
```

## Bauen über GitHub (ohne Terminal)

1. Neues Repo `kcb-psy` unter deinem Account anlegen und den Inhalt dieses Ordners hochladen.
2. **Actions → „KCB Psy release“ → Run workflow**, Version `1.1.0`, *dry_run* angehakt lassen.
3. Nach ein paar Minuten im Run unter **Artifacts** das Zip herunterladen
   (darin das Installationspaket und die Skin-Vorschauen).
4. Installieren wie beim Euclidier (Ordner nach `/tmp` kopieren, `sh install.sh`).
   **Das Installationsskript stoppt und startet MPC neu, vorher Projekt speichern.**
5. Wenn es auf der Force läuft: Workflow nochmal mit *dry_run* aus, dann entsteht ein Draft-Release.

Der Workflow `test` läuft bei jedem Push: Engine-Phasentest, der offizielle Wrapper-Hosttest, der Timing-Test
und ein Probelauf von Skin + Force-Look.

## Lokal testen

```sh
make test                                              # Engine
bash vst/test.sh                                       # Wrapper-Hosttest + Timing-Test (Checkout ../mpc-vst-plugins daneben)
```

## Hinweise

- MIDI-Noten starten samplegenau an ihrer Position im Block (SAMPLE_ACCURATE des Wrappers). Die Kopplung
  Kick ↔ Bass entsteht ohnehin intern samplegenau.
- CPU auf der Force noch nicht gemessen (`tools/bench.sh`); danach `vst/bench.txt` committen.
- Entwickelt mit Unterstützung von Claude (Anthropic)
