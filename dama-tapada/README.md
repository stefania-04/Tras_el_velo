# La Dama Tapada — Godot 4.3+ (capítulo 1 completo)

## La historia (4 escenas, 10–14 minutos)
| Escena | Qué pasa | Tiempo aprox. |
|---|---|---|
| 1 · `escena1_calle` | Mateo busca a su tío Casimiro: habla con 3 vecinos (3 pistas) y encuentra al detective. Aparece la Dama. | 3–4 min |
| 2 · `escena2_jefe` | Pelea contra la Dama Tapada con armas del suelo. Mateo, un niño de alma limpia, la vence. Ella huye entre lamentos y llantos. | 2–3 min |
| 3 · `escena3_persecucion` | El detective se une a Mateo. Persiguen los lamentos esquivando obstáculos. Una señorita hermosa con velo les señala el callejón más oscuro. Ahí duerme el tío (con su botella de caña, junto a un bote de basura). La señorita era la Dama: se vuelve calavera, se apagan los faroles (queda uno) y el detective (que no puede pelear porque tiene amores en cada provincia) le da a Mateo la lanza de chonta. | 3 min |
| 4 · `escena4_calavera` | Pelea final contra la Dama Calavera. Solo la lanza de chonta la hiere. Al ganar: el tío despierta mareado ("conocí a una linda chica"), se oyen otra vez los lamentos y sale "Continuará...". | 2–3 min |

## Cómo abrirlo
1. Godot 4.3 o superior (estándar, no .NET).
2. Import -> `project.godot`. F5 juega desde la escena 1 y todo está conectado.
3. Para probar solo una escena: ábrela y pulsa F6.

## Controles
- WASD / flechas: moverse · Espacio / Enter / clic: avanzar diálogos
- Peleas: Espacio / J / clic = atacar · E = recoger objetos · Enter o R = reintentar

## Archivos nuevos
- `scripts/escena3.gd`, `scenes/escena3_persecucion.tscn`: persecución, señorita, callejón, revelación.
- `scenes/escena4_calavera.tscn`: es la escena de pelea con `modo_final = true` en el nodo raíz.
- `scripts/dialogo.gd`: caja de diálogo reutilizable: `await dlg.decir([["Nombre", "texto"]])`.
- `scripts/obstaculo.gd`: cajones, barriles y botes (sólidos) de la persecución.
- `scripts/callejon.gd`: dibujo del callejón de la escena 3.
- `scripts/dibujo_dama.gd`: cara de calavera compartida por `dama.gd` y `dama_jefe.gd`.

## Qué cambió en archivos existentes
- `escena2.gd`: `modo_final` (escena 4: lanza, sin armas del suelo, epílogo); al ganar la escena 2 pasa a la 3.
- `dama_jefe.gd`: `calavera` (empieza en fase 2, dibujo de calavera).
- `armas.gd`: arma nueva "lanza" (daño 22, alcance 54).
- `npc.gd`: tipos nuevos `chica` y `tio`; el detective anima las piernas (`camina`).
- `fondo.gd`: `ancho`, `cantina` y `solo_farol` ajustables (la escena 3 usa un mundo de 2600 px).
- `arena.gd`: `callejon` (fondo de la escena 4). `jugador.gd`: `mult_velocidad` (correr).
- `dama.gd`: `calavera`.

## Ajustes rápidos
- Duración: vida del jefe (`vida_max`/`vida` en `dama_jefe.gd`), daño de la lanza (`armas.gd`), velocidad de la persecución (`jugador.mult_velocidad` en `escena3.gd`), obstáculos (`OBSTACULOS` en `escena3.gd`).
- Diálogos: listas de `["Nombre", "texto"]` en `escena1.gd`, `escena3.gd` y `_epilogo()` de `escena2.gd`.

## Exportar a web (GitHub Pages)
Project -> Export -> Web, renderer Compatibility, Thread Support desactivado. Exporta con el nombre `index.html`.

## Audio (todo el juego)
Todo el sonido pasa por `scripts/sonido.gd`, un autoload llamado **`Sonido`** (ya está registrado en `project.godot`).
Todos los sonidos son CC0 u originales (generados por código): sin derechos de autor y sin necesidad de dar crédito.

**Controles de audio:** `M` silenciar · `-` / `+` bajar / subir volumen. Se guarda en `user://audio.cfg`.

**Buses (se crean solos):** `Musica` (-8 dB) · `Ambiente` (-3 dB) · `SFX` (0 dB) → `Master` con limitador (evita saturar).

**Usar `Sonido` en tus scripts:**
```gdscript
Sonido.sfx("punch", -2.0)                    # efecto suelto (variante al azar)
Sonido.musica("musica_pelea", -3.0, 1.5)     # música con fundido; "" = silencio
Sonido.ambiente({"viento": -16.0}, 1.5)      # ambiente de la escena (reemplaza al anterior)
Sonido.bucle("llanto", -20.0, 1.0)           # bucle con nombre / ajustar volumen
Sonido.detener("llanto", 1.0)                # apagar con fundido
Sonido.voz("Mateo", 1.5)                     # blips de diálogo
```
Los volúmenes están en cada llamada (segundo parámetro, en dB: 0 = máximo, -6 = la mitad aprox.). Los nombres con varias variantes (`paso`, `punch`, `swish`...) están en `SONIDOS` dentro de `sonido.gd`.

| Dónde | Qué suena |
|---|---|
| Escena 1 | Música de cajita de música, viento y grillos · pasos · "blips" de voz por personaje · sonido al hablar, al conseguir pista y al faltar pistas · apagón y campana cuando aparece la Dama · golpe al final |
| Escena 2 | Música de pelea · swish distinto por arma · golpe distinto por arma (madera, metal, puño, crucifijo, lanza) · daño a Mateo · aviso, embestida, conjuro y orbes de la Dama · fases · canelazo y recoger armas · derrota · la Dama huye llorando (tu audio) |
| Escena 3 | Viento, grillos, tu llanto (sube al acercarte, baja con la señorita) · pasos · campana · latido · velo · golpe · apagón · dron oscuro · sonido de ítem |
| Escena 4 | Música final más pesada · mismos efectos de combate · victoria · llanto lejano y golpe de "Continuará..." |

Archivos en `audio/` (Kenney CC0: pasos, impactos, clics, campana, curar; el resto generado). Licencias de Kenney en `audio/LICENCIA_*.txt`.
