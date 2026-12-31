# VScript Coop Framework: Ejemplo de Uso de VScripts para Modificar L4D2

## ¿Qué es este repositorio?

Este repositorio es un ejemplo de cómo modificar Left 4 Dead 2 usando únicamente VScripts, el lenguaje de scripting del juego basado en Squirrel. Muestra cómo:

- Ajustar el Director y la dificultad según la cantidad de jugadores.
- Cambiar eventos y finales de mapas específicos y crear entidades mediante scripts.
- Evitar, con avisos y cambios de velocidad, que los supervivientes se separen (anti-rush, port de Anti-Rush 1.26 de SilverShot), con teletransportes opcionales apagados por defecto.
- Mostrar información de la partida y anuncios en un HUD.
- Agregar armas personalizadas.
- Cargar scripts y responder a eventos del juego mediante hooks.
- Omitir la introducción de los mapas.

Para instalarlo se necesita el plugin VScript File Replacer, que hace que el juego cargue estos scripts. También incluye un [Manual de VScript](#manual-de-vscript), con una [versión en inglés](#english-manual), que explica cómo funciona el framework de VScript, basado en la referencia [Valve Developer Community: L4D2 VScripts](https://developer.valvesoftware.com/wiki/L4D2_Vscripts).

Este repositorio recopila y adapta el trabajo de otros autores. Todos ellos se reconocen en la sección [Créditos](#créditos).

<a id="disclaimer"></a>

## ⚠️ DISCLAIMER

Léelo antes de instalar estos scripts en tu servidor de Left 4 Dead 2. Este mod cambia automáticamente algunas opciones del servidor. Las referencias de línea corresponden a la versión pública revisada y pueden variar tras los cambios descritos aquí.

**English summary:** This mod repeatedly overrides settings of other plugins, replaces generic scripts on every map, shows a hard-coded server tag and adds a custom weapon. Anti-rush player teleports are disabled by default and must be explicitly enabled. The script no longer changes `sv_steamgroup`. The commented `helms_deep` block has been removed. The anti-rush update (port of Anti-Rush 1.26, including `nowAntiRushStateMode` and `nowAntiRushDisableWithTank`) has not been tested on a game server yet; test it before using it in production.

### 1. Balanceador automático

El script ajusta automáticamente la dificultad según la cantidad de jugadores y **sobrescribe ajustes de otros plugins** que tengas instalados. Viene **activado por defecto**: `avar.nut:80` contiene `::nowActivateBalance <- 1`.

Se ejecuta al iniciar el modo, cuando entra o sale un jugador humano, cuando más del 50 % del mapa ha sido recorrido y un jugador entra al safe room, en varios eventos de `amap.nut`, y **cada 27 segundos después de que los supervivientes salen del área inicial** (`hooks.nut:181`).

Para desactivarlo, cambia esa línea de `avar.nut` a `::nowActivateBalance <- 0` y reinicia el servidor o vuelve a cargar tu `server.cfg`, porque los valores ya aplicados no se restauran solos. Esto desactiva el balanceador, pero no otras funciones independientes del mod. Ver [Balanceador automático](#balanceador-automático) para más detalles.

| Plugin o grupo de ajustes | Convars que modifica (`modifydirector.nut`, líneas 610-691) |
|---|---|
| Lockdown System | `lockdown_system-l4d2_tank_demolition_before`, `lockdown_system-l4d2_tank_demolition_after`, `lockdown_system-l4d2_opening_tank_interval` |
| Mutant Tanks | `mt_pluginenabled` (se activa con `1`) |
| Ajustes de Witches | `l4d_pwm_psychoticchargedamage`, `l4d_pwm_psychoticchargepower`, `l4d_pwm_psychoticchargerange`, `l4d_witch_damage_scale` |
| Ajustes de Boomers | `l4d_nbm_bileblast` |
| Plugin de habilidades de empujón de infectados especiales | `l4d_si_ability_enabled` (se activa con más de 7 jugadores; de lo contrario se desactiva) |
| Daño del Charger | `charger_dmg_punch`, `charger_dmg_firstpunch`, `charger_dmg_impact`, `charger_dmg_stumble`, `charger_dmg_pound` |
| Infectados comunes poco habituales | `l4d2_spawn_uncommons_autochance`, `l4d2_spawn_uncommons_autotypes`, `l4d2_spawn_uncommons_healthoverride` |
| Avisos por disparos | `l4d_shot_warns_common_enable`, `l4d_shot_warns_common_safe_area`, `l4d_shot_warns_common_tank_alive` |
| `balancer_hp.smx` | `balancer_hp_check_mode`, `balancer_hp_factor_tank`, `balancer_hp_factor_witch`, `balancer_hp_players_base`, `l4d_super_HPmultiple_boomer`, `l4d_super_HPmultiple_charger`, `l4d_super_HPmultiple_hunter`, `l4d_super_HPmultiple_jockey`, `l4d_super_HPmultiple_smoker`, `l4d_super_HPmultiple_spitter`, `l4d_super_HPmultiple_tank` |

### 2. Reemplazo de scripts con `vscripts_override.cfg`

En `vscripts_override.cfg:11`, la expresión `".+"` aplica las reglas principales a **todos los mapas**. Esas reglas reemplazan scripts genéricos como `coop`, `config`, `director_base`, `scriptedmode` y `server`, además de VSLib. El propio archivo advierte que los scripts generados en la carpeta de salida se sobrescriben.

El bloque comentado **`helms_deep`**, que provenía de la configuración de ejemplo de VScript File Replacer, **se eliminó** de `vscripts_override.cfg`.

**Antes de instalar o actualizar, haz una copia de tu `vscripts_override.cfg` y de cualquier script que hayas personalizado.** Si ya usas VScript File Replacer, combina tus reglas con las de este repositorio en lugar de reemplazar todo tu archivo. Consulta [Reemplazos generales y por mapa](#reemplazos-generales-y-por-mapa) y [Cambios por campaña y mapa](#cambios-por-campaña-y-mapa).

### 3. Marca fija en el HUD

`showplayers.nut:187` muestra en pantalla `33 F:{clientcount} | B: {killcout}`. El prefijo **`33` está escrito directamente en el código y es la marca de 33 Crew Coop**. Si usas este mod en tu servidor, cambia `33` por tu propia etiqueta o elimínalo. Ver [HUD](#hud).

### 4. Teletransporte anti-rush y armas personalizadas

- **Anti-rush:** port de Anti-Rush 1.26 de SilverShot (Silvers). Antes del final, cuando hay más de 2 jugadores, ayuda a mantener unido al equipo y cambia la velocidad de quien se separa. **Los teletransportes de jugadores adelantados o atrasados vienen desactivados** y deben activarse con `nowflTeleportRusher` y `nowflTeleportSlacker`. El teletransporte del atrasado solo ocurre si `nowflTeleportSlacker` es `true`. Las distancias son 1810 adelante y 990 atrás. `nowAntiRushStateMode` vale `1` por defecto y `nowAntiRushDisableWithTank` vale `false`. Esta actualización **aún no se ha probado en un servidor de juego**. Ver [Anti-rush](#anti-rush).
- **Armas personalizadas:** por defecto se carga el controlador de armas personalizadas y se reemplaza aproximadamente el 10 % de los puntos de aparición de armas cuerpo a cuerpo por un arma personalizada que dispara bolas de fuego. Ver [Armas personalizadas](#armas-personalizadas) para desactivarlo.

### 5. Grupos de Steam (`sv_steamgroup`)

Versiones anteriores de este repositorio forzaban `sv_steamgroup` con una lista de grupos de Steam de terceros, sin pedirles permiso. Pedimos disculpas a esos grupos y a los operadores de servidores que usaron el mod.

El script **ya no modifica `sv_steamgroup`**.

Cada operador configura su propio grupo en `server.cfg`. El único grupo que queda en el script es el de Jeremy, **33 Crew Coop (`39464742`)**, como ejemplo comentado:

```squirrel
// Ejemplo opcional para server.cfg de tu propio servidor:
// sv_steamgroup 39464742   // 33 Crew Coop. Reemplázalo por el ID de tu grupo.
```

Gracias al administrador de **AoC Gamers**, @lechuga16, por reportarlo en el [issue #1](https://github.com/jeremyvillanuevar/vscripts_custom/issues/1).

### 6. Anti-rush sin probar en un servidor

La actualización del anti-rush (port de Anti-Rush 1.26, incluidas `nowAntiRushStateMode` y `nowAntiRushDisableWithTank`) **aún no se ha probado en un servidor de juego**. Pruébala antes de usarla en producción.

---

## Contenido

- [Instalación](#instalación)
- [Actualización desde versiones anteriores](#actualización-desde-versiones-anteriores)
- [Funciones del servidor](#funciones-del-servidor)
- [Cambios por campaña y mapa](#cambios-por-campaña-y-mapa)
- [Manual de VScript](#manual-de-vscript)
- [English manual](#english-manual)
- [Créditos](#créditos)

## Instalación

Uso de este framework:

1. **[REQUIRED]** Instala el plugin [L4D2 & CS:GO] **VScript File Replacer** (ver enlace y autor en [Créditos](#créditos)).
2. Haz una copia de seguridad de tu configuración actual. Sube `vscripts_override.cfg` a `left4dead2\addons\sourcemod\data`, o combínalo con el que ya tengas.
3. Copia todos los archivos del GitHub a `left4dead2\scripts\vscripts\vscripts_custom`.
4. Revisa el [DISCLAIMER](#disclaimer) y personaliza las opciones de abajo antes de abrir el servidor.

### Archivos principales

| Archivo | Descripción |
|---|---|
| `coop.nut` | Activa Scripted Mode, sus scopes, hooks y callbacks, y crea variables globales disponibles en todos los scopes. |
| `config.nut` | Opciones de jugabilidad heredadas del mod original. En `coop.nut` su carga está comentada, por lo que varios valores efectivos se definen en `avar.nut`. |
| `debug.nut` | Define las variables de depuración `DEBUG`, `DEBUGSPEED`, `DEBUGAR` y la variable `DEDICATED`. |
| `server.nut` | Carga los demás archivos del framework. |
| `amap.nut` | Implementa cada script local llamado desde `vscripts_override.cfg`; trabaja en el scope local (lógica basada en TADM). |
| `a*.nut` | Datos y funciones del mod Alternate Difficulties (lógica basada en TADM). |
| `modifydirector.nut` | Balancea las variables del juego según los jugadores y la dificultad; modifica el scope del mapa. |
| `hooks.nut` | Procedimientos asociados (hooks) a eventos del juego. |
| `showplayers.nut` | Métodos del HUD. |
| `announcedirector.nut` | Métodos de apoyo para anuncios. |
| `debug_directoroptions.nut` | Muestra las opciones de `DirectorOptions` de todos los scopes. |
| `VSLib.nut`, `vslib/` | La librería VSLib (ver [Créditos](#créditos)). |

## Actualización desde versiones anteriores

Si usaste una versión anterior de este repositorio, puedes borrar el archivo `_vslib_global_cache.tbl` con el servidor detenido, para que no queden datos de jugadores almacenados. Esta versión ya no crea ni lee ese archivo y ya no guarda direcciones IP.

English: If you used a previous version, you can delete `_vslib_global_cache.tbl` with the server stopped; this version no longer creates or reads that file and no longer stores IP addresses.

## Funciones del servidor

### Balanceador automático

La función `setBalanceDirectorOptions()` de `modifydirector.nut` decide qué ajustes aplicar:

- **Fuera del final:** `BalanceDirectorOptions()` ejecuta `EnforceStartCvars()`, que vuelve a escribir valores de salud al revivir, daño por fuego, comportamiento de bots y detección de infectados, además de todos los convars de la [tabla del DISCLAIMER](#1-balanceador-automático). Algunos valores cambian con 6 o 7 jugadores y con más de 7.
- **Durante el final o un evento de recolección:** `BalanceFinaleDirectorOptions()` ajusta las opciones del Director, como la cantidad de infectados, especiales y jefes.
- El balanceador no actúa a través de esa función cuando `nowinScriptfromaMap` es verdadero.

Si quieres conservar el balanceador pero usar tus propios valores para algún plugin, edita los valores locales de `EnforceStartCvars()`. Los cambios hechos desde la consola durante la partida pueden volver a sobrescribirse en la siguiente ejecución del balanceador.

Para desactivarlo por completo, edita `avar.nut:80`:

```squirrel
::nowActivateBalance <- 0
```

Otros scripts del mod siguen aplicando sus propios cambios de jugabilidad aunque desactives el balanceador.

### Reemplazos generales y por mapa

`vscripts_override.cfg` es la configuración del plugin VScript File Replacer:

- **Todos los mapas (`".+"`, línea 11):** carga los archivos de este repositorio en lugar de los scripts correspondientes y desactiva los mensajes de depuración de los jukebox.
- **Mapas específicos (desde la línea 186):** reemplaza determinados scripts de campañas concretas por `amap.nut`, que contiene la lógica personalizada de esos mapas. La sección `c8m1_apartment` está comentada.
- Para dejar de usar la lógica personalizada de un mapa concreto, comenta su sección en `vscripts_override.cfg`. Para limitar el mod a ciertos mapas, cambia la expresión general `".+"` por el patrón de mapas que quieras.

Reglas activas por mapa:

| Mapa | Script reemplazado por `amap.nut` | Línea |
|---|---|---|
| `c1m1_hotel` | `c1m1_reserved_wanderers` | 186 |
| `c1m2_streets` | `c1_streets_ambush`, `c1_gunshop_quiet` | 194 |
| `c1m4_atrium` | `c1m4_atrium`, `c1m4_atrium_finale` | 205 |
| `c2m5_concert` | `c2m5_concert_finale` | 216 |
| `c3m4_plantation` | `c3m4_plantation_finale` | 223 |
| `c4m5_milltown_escape` | `c4m5_milltown_escape_finale` | 230 |
| `c5m5_bridge` | `c5m5_bridge_coop` | 237 |
| `c6m3_port` | `c6m3_port_finale` | 245 |
| `c7m3_port` | `c7m3_port_finale` | 253 |
| `c8m5_rooftop` | `c8m5_rooftop_finale` | 274 |
| `c9m2_lots` | `c9m2_lots_finale` | 281 |
| `c10m5_houseboat` | `c10m5_houseboat_finale` | 288 |
| `c11m5_runway` | `c11m5_runway_finale` | 295 |
| `c12m5_cornfield` | `c12m5_cornfield_finale` | 302 |
| `c14m2_lighthouse` | `c14m2_lighthouse_finale` | 309 |

Los detalles de cada mapa están en [Cambios por campaña y mapa](#cambios-por-campaña-y-mapa).

### HUD

`showplayers.nut` muestra los contadores de jugadores e infectados y los avisos de la partida.

```squirrel
local hudtip2 = HUD.Item("33 F:{clientcount} | B: {killcout}");
```

En `showplayers.nut:187`, cambia `33` por la etiqueta de tu servidor. Por ejemplo, para no mostrar ninguna etiqueta:

```squirrel
local hudtip2 = HUD.Item("F:{clientcount} | B: {killcout}");
```

Para ocultar este HUD, cambia `::Show_Player_Hud<-true;` a `::Show_Player_Hud<-false;` en `avar.nut:85`. Los avisos de entrada y salida de jugadores y otros eventos siguen usando `ShowHUDTicker()`.

### Anti-rush

`portedAntiRushPlugin()` (`atfunc.nut:683`) es un port a VScript de **Anti-Rush 1.26** de SilverShot (Silvers). Se ejecuta cada segundo. Con `nowAntiRushFinale` en `0`, funciona antes del final si hay más de 2 jugadores, o siempre que esté activo el modo de depuración. Esta actualización **aún no se ha probado en un servidor de juego**.

- Ordena a los supervivientes por distancia de flujo, de mayor a menor.
- Las distancias de este mod son **1810** adelante y **990** atrás (`nowAntiRushRangeLead` y `nowAntiRushRangeLast`). Anti-Rush 1.26 usa 3000.
- Si se activa el teletransporte de jugadores adelantados, advierte a quien se adelanta demasiado y lo teletransporta junto a otro superviviente; ese teletransporte también provoca un evento de pánico.
- El teletransporte de quien se queda atrás solo ocurre si `nowflTeleportSlacker` es `true`, y lo coloca junto al superviviente con el que se comparó.
- Los avisos previos se repiten como mucho cada **15** segundos (`nowAntiRushWarnTime`) y los avisos de acción cada **10** segundos (`nowAntiRushTime`).
- Reduce la velocidad de quien va adelante y aumenta la de quien va atrás.
- Puede mover Tanks hacia el jugador que va adelante (`nowflTankAhead`). Eso es independiente de `nowAntiRushDisableWithTank`.
- En los modos 1 y 2 se excluyen del cálculo quienes están incapacitados (si `nowAntiRushIncapped` lo pide), curando, reanimando, cargados o golpeados por un Charger, o en un ascensor. No se teletransporta a quien está inmovilizado.
- El drenaje de vida, el flash y el sonido vienen **apagados** (`nowAntiRushHealth`, `nowAntiRushHealth2`, `nowAntiRushFlash` y `nowAntiRushSound`).

Controles en `coop.nut` (el autor del plugin original está en [Créditos](#créditos)):

Los dos teletransportes de supervivientes vienen **desactivados por defecto (`false`)**. Para activarlos, establece explícitamente en `true` la variable correspondiente.

| Variable | Línea | Efecto |
|---|---|---|
| `nowflTeleportRusher` | 21 | **`false` por defecto.** Cámbiala a `true` para activar el aviso y el teletransporte de quienes se adelantan. |
| `nowflTeleportSlacker` | 23 | **`false` por defecto.** Controla el teletransporte de quienes se quedan atrás. Cámbiala a `true` para activarlo. |
| `nowflSpeedAhead` | 25 | Reduce la velocidad de los jugadores adelantados. |
| `nowflSpeedBehind` | 27 | Aumenta la velocidad de los jugadores atrasados. |
| `nowflTankAhead` | 29 | Mueve los Tanks hacia el jugador adelantado. |
| `nowAntiRushPlayers` | 31 | Mínimo de supervivientes con flujo válido. **`3` por defecto.** |
| `nowAntiRushFinale` | 32 | **`0` por defecto:** el anti-rush se apaga al empezar el final. `1` lo deja activo en finales. `2` solo en finales de tipo gauntlet. |
| `nowAntiRushIncapped` | 33 | **`0` por defecto.** Cuántos incapacitados hacen falta para excluirlos del cálculo de flujo. |
| `nowAntiRushHealth` | 34 | Vida quitada por segundo a quien se adelanta. **`0` por defecto.** |
| `nowAntiRushHealth2` | 35 | Vida quitada por segundo a quien se queda atrás. **`0` por defecto.** |
| `nowAntiRushFlash` | 36 | Flash al drenar vida. **`0` por defecto** (apagado). |
| `nowAntiRushSound` | 37 | Sonido al drenar vida. **Cadena vacía por defecto** (apagado). |
| `nowAntiRushWarnTime` | 38 | Intervalo del aviso previo. **`15.0` por defecto.** `0` lo apaga. |
| `nowAntiRushTime` | 39 | Intervalo del aviso de acción y de los teletransportes. **`10` por defecto.** |
| `nowAntiRushDisableWithTank` | 43 | **`false` por defecto**, igual que Anti-Rush 1.26: el anti-rush sigue activo aunque haya Tanks vivos. Cámbiala a `true` para desactivar el anti-rush mientras haya cualquier Tank vivo. |
| `nowAntiRushStateMode` | 48 | Estados especiales: incapacitado, curando, reanimando, cargado o golpeado por un Charger, o en un ascensor. **`1` por defecto.** `0` ignora esos estados y teletransporta como siempre. `1` bloquea los teletransportes mientras cualquier superviviente esté en uno de esos estados. `2` teletransporta a todos junto a ese superviviente, solo si `nowflTeleportRusher` o `nowflTeleportSlacker` está activo; si ambos están apagados, el modo 2 no hace nada. No teletransporta a quien está inmovilizado y reutiliza el intervalo de `nowAntiRushTime`. |
| `nowAntiRushRangeLead` | 49 | Distancia para considerar adelantado. **`1810` por defecto.** |
| `nowAntiRushRangeLast` | 50 | Distancia para considerar atrasado. **`990` por defecto.** |

El teletransporte de los jugadores atrasados solo ocurre cuando `nowflTeleportSlacker` es `true`. Para desactivar todo el anti-rush, comenta la llamada `portedAntiRushPlugin(arg);` de `atfunc.nut:180`.

### Armas personalizadas

`scriptedmode.nut:104-119` carga `custom_weapon_controller.nut` y registra `custom_riotshield.nut`, un arma personalizada que dispara bolas de fuego (ver [Créditos](#créditos)). El valor `10` de `SetReplacePercentage("riotshield", 10)` indica el porcentaje aproximado de puntos de aparición de armas cuerpo a cuerpo que se reemplazan.

- Para desactivar estas armas, comenta en `scriptedmode.nut` el bloque de carga y registro (líneas 104-119). Si otro script de tu servidor carga `scriptedmode_addon.nut`, desactiva también allí la misma arma (líneas 17 y 21-25).
- Para reducir o aumentar su presencia, cambia el `10` en la línea 118.
- `custom_barnacle.nut` y `custom_weapon_controller_firebreath.nut` están incluidos en el repositorio, pero no se cargan por defecto.

El bloque de `scriptedmode.nut` debe comentarse completo, sin dejar llamadas posteriores a un controlador que no se haya cargado.

## Cambios por campaña y mapa

Esta lista conserva las notas originales, en inglés, de los cambios de cada mapa. Se mantienen las marcas `???????`, que indican detalles pendientes de confirmar.

Estas notas provienen de la configuración **Sky**, al igual que los scripts de evento `sky_*` adaptados en `amap.nut`. Otros arreglos y scripts por mapa se basan en TADM, en la actualización comunitaria de mapas y en los scripts originales del juego. Los autores y enlaces están en [Créditos](#créditos).

### Dead Center

#### Map 1: Hotel

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `amap.nut:203-234` adapta `sky_event_c1m1_hotel.nut` de Sky. `anv_maptrigs.nut:18-45` reproduce el arreglo del atajo del balcón de la Community Update (ver [Créditos](#créditos)).

- You must now call the elevator, which will trigger horde. (Duration: 40 sec / Holdout Bonus: 20 pts)
- An SMG spawn has been placed near the elevator, to help you battle the horde and SI.
- Minor event before the Saferoom, will not trigger horde. ???????
- Map may contain random weather, small rains. ????????

#### Map 2: Streets

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `amap.nut:241-382` adapta scripts de evento de Valve. Autor de los scripts originales: Valve; adaptados en este repositorio.

- A few minor "LoS-Blockers" added to the blocked Bridge fences.??????
- The bushes and trees below the bridge have grown closer, forcing Survivors to walk around.
- Added an Event near the bridge; Explosion + Flying Cars, triggering Horde (Duration: 45 sec / Holdout Bonus: 40 pts)

#### Map 4: Atrium

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added a hittable for Tank.???????

### Dark Carnival

#### Map 1: Highway

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added a hittable for early Tanks
- Added an Event; A plane crashes at the destroyed bridge, triggers Horde + Flying Car (Duration: 40 sec / Holdout Bonus: 20 pts)
- Added an Event; Survivors need to start the Van so that it will push through the barricade and cause an explosion, triggers Horde (Duration: 40 sec)
- Map may contain random weather, small rains and storm.

#### Map 2: Fairgrounds

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Opened up the Fencing where you leave the building, Items can spawn in this open area.
- Added a Scavenge Event: You need to collect 6 Cans to set the Wood on fire before the corridor (1 Can = 12 Extra Pts) Horde is triggered (Duration: 70 sec / Holdout Bonus: 40 pts)
- Map may contain random weather, small rains and storm.

#### Map 3: Coaster

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event where Survivors need to find a bomb to blow up the wall blocking the end of the Tunnel of Love, triggers small horde-wave. A Tank can disable this event.
- Map may contain random weather, small rains and storm.

#### Map 4: Barns

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `anv_maptrigs.nut:59-88` reproduce el arreglo del techo de los graneros de la Community Update (ver [Créditos](#créditos)).

- Added a Tank Spawning Event; Tank will spawn as you exit the building and enter the open area.
- The military chopper will crash and a Tank escapes out of its cargo bay.
- Two dumpsters have been added near the Tank's drop to help it fend off attackers.
- Tank will be unchippable during the dropdown.
- You can't rush past the open area, the area is closed off until the Tank dies.
- Map may contain random weather, small rains and storm.

#### Map 5: Concert

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `anv_maptrigs.nut:93` reproduce el arreglo del trigger del estadio de la Community Update (ver [Créditos](#créditos)). El final de `amap.nut:791-926` parte del script de Valve `c2m5_concert_finale`.

- Standard Promod Changes.

### Swamp Fever

#### Map 1: Plank Country

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The Ferry Event has been changed into a Scavenge Event, collect 6 cans and fill up the generator to power the Ferry (12 Pts per Can)
- Map may contain random weather, small rains.

#### Map 2: Swamp

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event 92% Before the Saferoom Area; Fire the Military Tank to clear the barricade, Triggers Horde (Duration: 60 sec / Holdout Bonus: 40 pts)

#### Map 3: Shanty Town

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Modified Event; Survivors will have to blow up the houses to clear the way, Triggers Event Horde (Duration: 60 sec / Holdout Bonus: 40 pts)
- Map may contain random weather, small rains.

#### Map 4: Plantation

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: en `anv_maptrigs.nut` este final solo tiene el comentario de arreglo de spawn vacío, sin código debajo. No encontré ese comentario en la Community Update: sin confirmar.

- Standard Promod Changes.

### Hard Rain

#### Map 1: Milltown A

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Blocked access to the roof by using the White Car (Removed when Survivors climb onto the roof through the Burger Tank)
- At the treehouse, the house on the right has a gas leak and will explode, triggers horde (Duration: 50 sec / Holdout Bonus: 40 pts)

#### Map 2: Sugarmill A

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- An "infected ladder" in the form of a branching bush is added for quick access to the roof of the Safehouse
- Modified Elevator Event to require Cans to be poured into the generator to power up the Elevator (6 Cans which give 12 Pts Each)
- Added a few "LoS-Blockers" to the Event Area, allowing Spawns for Infected.

#### Map 3: Sugarmill B

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event right as the Survivors leave the Safehouse, Triggers Horde (Duration: 45 sec / Holdout Bonus: 40 pts)

#### Map 4: Milltown B

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event after the Survivors leave the saferoom, Tank will jump out of a burning Airplane and will be immune to chip for 4 Seconds. Tank spawn will be static at 21%.

#### Map 5: Milltown Escape

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Standard Promod Changes.

### The Parish

#### Map 1: Waterfront

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event near the end Saferoom, opening the door to the Kitchen will trigger an Event Horde (Duration: 35 sec / Holdout Bonus: 40 pts)

#### Map 2: Park

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The Survivors have to find a keycard for the CEDA Trailer or they will be unable to enter it.
- Map may contain random weather, small rains.

#### Map 3: Cemetery

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- An event has been added 16% into the map, Survivors have to shoot toxic waste barrels to clear the way, this Triggers Horde (Duration: 50 sec/ Holdout Bonus: 40 pts)
- At the Car Park, an Airstrike will hit the bridge above, causing Cars to drop down, no Horde is triggered.
- The route through the Cemetery is modified to be longer.

#### Map 4: Quarter

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The tractor event has turned into a Scavenge Event, Survivors have to fill up the Tractor with 6 Cans (each give 12 Pts) to activate it.

#### Map 5: Bridge

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `amap.nut:1090-1204` usa entidades `jeremytimer1`, `jeremytimer2` y `c5m5jeremy1`. Es un indicio de trabajo propio, no una prueba de autoría. Origen externo: sin confirmar.

- Standard Promod Changes.

### No Mercy

#### Map 1: Apartment

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- When you exit the corridors a car will explode and turn on an alarm, this will trigger a horde unless Tank is up (Duration: 50 sec/ Holdout Bonus: 40 pts)

#### Map 2: Subway

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The event area is cleared, Survivors are free to pass through.
- An event has been added as you exit the building after the original event area, a truck will ram into the barricade and cause Horde to spawn (Holdout Duration: 60 sec/ Holdout Bonus: 80 pts) (Endless horde)

#### Map 3: Sewers

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The original Event has been removed.
- Event has been added, Survivors have to shoot the gaspumps to force the power pole to fall and create a path for the Survivors, the pole is under heavy electricity and will set the roof under electric charge, dealing damage to Survivors (Duration: 60 sec/ Holdout Bonus: 40 pts)

#### Map 4: Interior

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- A Scavenge Event has been added before the Elevator event, Survivors will have to collect Cola bottles (12 Pts per 6Pack) in trade for clearing the path, the explosion will trigger mini-hordes (5-10 common waves)
- A ladder has been added in the Elevator shaft (Not recommended to fast-climb here)
- The wall on the left after exiting the elevator up top has been removed.

#### Map 5: Rooftop

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Standard Promod Changes.

### Dead Air

#### Map 1: Greenhouse

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- New panic-event at 85% is added, survivors have to douse the fire in one of the rooms with the help of fire extinguishing system. It activates the horde. (Duration: 50 sec/ Holdout Bonus: 40 pts)
- Map may contain random weather, small rains and storm.

#### Map 2: Offices

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- New panic-event at 85% is added, survivors have to activate the motor winch to wrest barricaded doors. It activates the horde. (Duration: 40 sec)
- If Tank spawns at 90% the player has to pass through the alley (backdoor, behind the office building) to get inside the office building.
- Map may contain random weather, small rains and storm.

#### Map 3: Garage

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- New panic-event at 70% is added, infected plane passengers getting through the aircraft door, activating the event. (Duration: 45 sec/ Holdout Bonus: 40 pts)
- Map may contain random weather, storm.

#### Map 4: Terminal

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Panic-event is modified to be more like scavenge mode, survivors have to gather 6 cans and fill the van. (12 points for a can)
- Map may contain random weather, small rains and storm.

#### Map 5: Runway

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: en `anv_maptrigs.nut` este final solo tiene el comentario de arreglo de spawn vacío, sin código debajo. No encontré ese comentario en la Community Update: sin confirmar.

- Standard Promod Changes.

### Death Toll

#### Map 1: Caves

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- At the start of the map, the Survivors must clear the path by cutting down a tree. After the tree has collapsed, a holdout event will commence (Duration: 55 sec/ Holdout Bonus: 40 pts)

#### Map 2: Drainage

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The default event has been modified to incorporate Scavenge elements. The Survivors must collect 6 canisters in order to fuel the generator which is powering the bridge.
- Map may contain random weather, small rains.

#### Map 3: Ranchhouse

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- The default event has been removed. A new holdout event (Duration: 115 sec/ Holdout Bonus: 100 pts) has been added at ~80%. The Survivors must take out the cemetery gates with the use of oxygen tanks. This event is endless and must be rushed once the path is clear.
- Map may contain random weather, small rains and storm.

#### Map 4: Ranchhouse

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Panic-event is modified, before rushing survivors have to fill the forklift with the help of gasoline tanker. First part event is of holdout type (Duration: 40 sec/ Holdout Bonus: 40 pts)

#### Map 5: Houseboat

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: en `anv_maptrigs.nut` este final solo tiene el comentario de arreglo de spawn vacío, sin código debajo. No encontré ese comentario en la Community Update: sin confirmar.

- Standard Promod Changes.

### Blood Harvest

#### Map 1: Hilltop

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Added an Event to the end of the bridge, Survivors have to blow up the car to clear the path. Horde will spawn (Duration: 50 sec/ Holdout Bonus: 20 pts)
- Added a Hittable for Tank at the end of the Map
- Map may contain random weather, small rains and severe storm.

#### Map 2: Train Tunnel

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Event Added; After passing the Original Door Alarm event, Survivors need the manual brake handle to allow the outside Traincart to move forward and crash into the Car Hangar, which will set off Alarms with endless horde. Survivors need to shutdown the Car Engines by shooting at them. (After shutdown Horde will stop after 20 sec)
- Added a hittable Van for the Tank on the Car Hangar.

#### Map 3: Bridge

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).

- Event modified; The Survivors will need to fill up the Generator with 6 Cans (12 Pts each) and then alert the Military through the Radio which will take down the bridge in 20 Seconds. Event Horde is Endless until a Survivor makes it to the saferoom.

#### Map 4: Barn

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: `anv_maptrigs.nut:160-202` reproduce el arreglo de la horda del puente de la Community Update (ver [Créditos](#créditos)).

- Tank spawn will be static at 21%. The Tank spawns in one of the Trucks and has to hit the explosive barrels inside, this will send the Tank flying to the Survivors location, Everyone will see the cut-scene from the Tank's Point of View!

#### Map 5: Cornfield

> Fuente de estas notas: README de la configuración Sky, [Attano/Sky](https://github.com/Attano/Sky) (JaneDoe, Electrik y Visor).
> Código: en `anv_maptrigs.nut` este final solo tiene el comentario de arreglo de spawn vacío, sin código debajo. No encontré ese comentario en la Community Update: sin confirmar.

- Standard Promod Changes.

La presentación sobre la carga de scripts por mapa está enlazada en [Créditos](#créditos).

Nota del manual original: *Working on Sky Entities Features using Stripper*.

## Manual de VScript

Este manual se basa en la referencia [Valve Developer Community: L4D2 VScripts](https://developer.valvesoftware.com/wiki/L4D2_Vscripts).

### Scopes y DirectorOptions

El lenguaje VScript se maneja por scopes (alcances).

```text
Los Scopes para el scripting son:
1 DirectorBase (director_base.nut está en este framework)
2 Mapa ([nombredemapa].nut y [nombredemapa_nombredemodo].nut)
3 Local / Script del Momento ([cualquiernombredescript].nut)
4 Modo / Challenge ([nombredemodo].nut)

Cada Scope tiene sus propias variables como las opciones del director
llamadas DirectorOptions.

DirectorOptions es una tabla y ahí dentro 
de ella se guardan los parámetros como CommonLimit,
MaxSpecials, algunos de estos están detallados 
en el script de este framework: modifydirector.nut

Cada parámetro de DirectorOptions se ejecuta por descendencia en los VScripts
En este orden de Script
4 Modo
3 Local
2 Mapa

Las opciones del director se toman en orden del más bajo sobreescribe a los demás.
Ejemplo: Parámetro CommonLimit es DirectorScript.DirectorOptions.CommonLimit
En local // DirectorScript.MapScript.LocalScript.DirectorOptions.CommonLimit = 0
En map // DirectorScript.MapScript.DirectorOptions.CommonLimit = 9999
CommonLimit en el Juego sería 0 porque local es más descendente

Cuando un vscript de un scope se ejecuta 
y llama realizando un include a otro, 
crea todo en el mismo scope.
Ejemplo: VScript director_base.nut del scope 1 DirectorBase
incluye a: includes tieh.nut, entonces tieh.nut 
esta en el scope 1 DirectorBase

Al generar un VScript de Scope 4, automáticamente se crea
inclusdes de programación avanzada.
Para esto se debe generar el vscript de modo
que lleva el nombre del gamemode, como coop.nut
Así, se habilita el vscript de modo "scripted mode" y se pueden usar
vscript de mapa con el como [nombremapa_nombremodo], como c1m1_hotel_coop.nut
```

### Orden de ejecución en cada mapa

Cada Mapa Ejecuta los VScripts en este orden

```text
mapspawn //anniversary
--- VSCRIPT: Exec: <anv_functions>
--- VSCRIPT: Exec: <response_testbed>
--- VSCRIPT: Exec: <rulescript_base>
--- VSCRIPT: Exec: <response_rules>
internal preparation for scripted mode: //crea los callbacks hooks y un director default para el mode
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
mode //coop
map_coop
--- VSCRIPT: Exec: <sm_stages>
director_base //
anv_mapfixes.nut //anv
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
mode //coop 
map_coop
--- VSCRIPT: Exec: <sm_stages>
director_base // 
local script //
```

### Búsqueda de texto

Es facil buscar en la biblioteca de vscript usando el comando en windows

```text
findstr /N /S /I palabraabuscar *
```

## English manual

### VScript manual (English)

```text
Scopes for scripting are:
1 DirectorBase (director_base.nut en este framework)
2 Map ([mapname].nut and [mapname_modename].nut)
3 Local / Script of the Moment ([anyscriptname].nut)
4 Mode / Challenge ([modename].nut)

Each scope has its own variables like the director's options
called DirectorOptions.

DirectorOptions is a table and in there
from it the parameters are saved as CommonLimit,
MaxSpecials, some of these are detailed
in the script of this framework: modifydirector.nut

Each parameter of DirectorOptions is executed by descent in VScripts
In this script order
4 Mode
3 Local
2 Map

The director's choices are made in order of the lowest, overwriting the others.
Example: CommonLimit parameter is DirectorScript.DirectorOptions.CommonLimit
In local // DirectorScript.MapScript.LocalScript.DirectorOptions.CommonLimit = 0
In map // DirectorScript.MapScript.DirectorOptions.CommonLimit = 9999
CommonLimit in-game would be 0 because local is more descending

When a vscript of a scope is executed
and calls making an include to another,
create everything in the same scope.
Example: VScript director_base.nut of scope 1 DirectorBase
includes a: includes tieh.nut, then tieh.nut
is in scope 1 DirectorBase

When generating a Scope 4 VScript, it automatically creates
includes from scripts of advanced programming.
For this, the vscript must be generated 
named after the gamemode, such as coop.nut
Thus, the vscript mode "scripted mode" is enabled and you may use
map vscript with it like [mapname_modename], such as c1m1_hotel_coop.nut
```

### Installation and files

```text
Using this Framework

Installation:
[REQUIRED] Install the plugin: [L4D2 & CS: GO] VScript File Replacer (see Créditos)
First upload the vscripts_override.cfg file to left4dead2\addons\sourcemod\data
Copy all files from github to left4dead2\scripts\vscripts\vscripts_custom

Explanation of Files:
coop.nut: Enables Scripted Mode: Scope and VScript Hooks and Callbacks
and Create Global Variables (used in all scopes)
debug.nut: Enable debugging as a DEBUG variable
amap.nut: Implement every script called in vscripts_override
working on the Local Scope (logic based on TADM, see Créditos).
a*.nut: (logic based on TADM, see Créditos).
modifydirector.nut: Balances the game variables based on players and difficulty
changing the Map Scope.
hooks.nut: Procedures attached (hooked) to Game Events.
showplayers.nut: Hud methods.
announcedirector.nut: Ads support methods.
debug_directoroptions.nut: Displays the DirectorOptions options for all Scopes.
VSLib: VSLib library (see Créditos)
```

### Execution order and search

```text
Each Map Executes the VScripts in this order
mapspawn // anniversary
--- VSCRIPT: Exec: <anv_functions>
--- VSCRIPT: Exec: <response_testbed>
--- VSCRIPT: Exec: <rulescript_base>
--- VSCRIPT: Exec: <response_rules>
internal preparation for scripted mode: // create callbacks hooks and a default director for the mode
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
mode // coop
map_coop
--- VSCRIPT: Exec: <sm_stages>
base_director //
anv_mapfixes.nut // anv
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
mode // coop
map_coop
--- VSCRIPT: Exec: <sm_stages>
base_director //
local script //

It's easy to search the vscript library using the command in windows
findstr /N /S /I searchword *
```

### Holdout example

```text
En holdout example
mapspawn //anniversary
--- VSCRIPT: Exec: <anv_functions>
--- VSCRIPT: Exec: <response_testbed>
--- VSCRIPT: Exec: <rulescript_base>
--- VSCRIPT: Exec: <response_rules>
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
--- VSCRIPT: Exec: <holdout>
--- VSCRIPT: Exec: <c10m5_houseboat_holdout>
--- VSCRIPT: Exec: <sm_resources>
--- VSCRIPT: Exec: <entitygroups/ammo_crate_group>
--- VSCRIPT: Exec: <entitygroups/wall_barricade_group>
--- VSCRIPT: Exec: <entitygroups/window_barricade_group>
--- VSCRIPT: Exec: <entitygroups/buildable_minigun_group>
--- VSCRIPT: Exec: <entitygroups/defib_cabinet_group>
--- VSCRIPT: Exec: <entitygroups/footlocker_throwables_group>
--- VSCRIPT: Exec: <entitygroups/health_cabinet_group>
--- VSCRIPT: Exec: <entitygroups/resupply_helicopter_group>
--- VSCRIPT: Exec: <entitygroups/placeable_resource_group>
--- VSCRIPT: Exec: <entitygroups/med_cabinet_group>
--- VSCRIPT: Exec: <entitygroups/tier1_weapon_cabinet_group>
--- VSCRIPT: Exec: <entitygroups/tier2_weapon_cabinet_group>
--- VSCRIPT: Exec: <entitygroups/tank_manhole_group>
--- VSCRIPT: Exec: <entitygroups/cooldown_extension_button_group>
--- VSCRIPT: Exec: <entitygroups/wrongway_barrier_group>
--- VSCRIPT: Exec: <entitygroups/rescue_helicopter_group>
--- VSCRIPT: Exec: <entitygroups/hintboard_group>
--- VSCRIPT: Exec: <entitygroups/combiner_group>
--- VSCRIPT: Exec: <sm_stages>
--- VSCRIPT: Overriding script: <director_base> <vscripts_override/director_base>
--- VSCRIPT: Exec: <anv_mapfixes>
--- VSCRIPT: Exec: <scriptedmode>
--- VSCRIPT: Exec: <sm_utilities>
--- VSCRIPT: Exec: <sm_spawn>
--- VSCRIPT: Exec: <holdout>
--- VSCRIPT: Exec: <c10m5_houseboat_holdout>
```

## Créditos

| Componente | Autor(es) | Fuente/enlace | Uso en este repo |
|---|---|---|---|
| VSLib | LuKeM (Neil - 119) y [Rayman1103](https://steamcommunity.com/id/Rayman1103) | [L4D2Scripters/vslib](https://github.com/L4D2Scripters/vslib); [Rayman1103's Mutation Mod, enlazado en los créditos originales](https://steamcommunity.com/sharedfiles/filedetails/?id=121070254) | Librería incluida; base de `coop.nut`, del manejo de jugadores y entidades y de otros scripts |
| VScript File Replacer | Silver (SilverShot) | [SilvDev/VScript_File_Replacer](https://github.com/SilvDev/VScript_File_Replacer) | Plugin requerido para instalar el mod; la estructura de `vscripts_override.cfg` proviene de su configuración de ejemplo |
| `amap.nut` y archivos `a*.nut` (The Alternate Difficulties Mod, TADM, versión 2.5) | jetSetWilly II (cabecera de los archivos); un mod de China | [Steam de jetSetWilly II](https://steamcommunity.com/id/jetsetwillyuncensored/); XYGamers (no disponible) | Lógica por mapa de `amap.nut` y datos y funciones de los archivos `a*.nut`. `amap.nut` también incluye eventos de Sky adaptados (ver la fila de Sky) |
| Notas y eventos por mapa de Sky | JaneDoe, Electrik y Visor; Stripper: JaneDoe y Electrik | [Attano/Sky](https://github.com/Attano/Sky) | Notas de [Cambios por campaña y mapa](#cambios-por-campaña-y-mapa); scripts `sky_event_c1m1_hotel.nut`, `sky_events_in_front.nut`, `sky_events_in_any_where.nut`, `sky_events_silent.nut` y `sky_scavenge_cans_cvars.nut`, adaptados en `amap.nut` |
| anv_maptrigs.nut | Tsuey, Jacob y Rayman1103, con contribuciones de Daroot Leafstorm | [L4D2 Community Update](https://github.com/Tsuey/L4D2-Community-Update); [Dev Thread: Map fixes for Valve](https://steamcommunity.com/app/550/discussions/1/1651043320659915818/) | Arreglos de triggers de la actualización comunitaria The Last Stand / L4D2 Community Update, incluidos en `anv_maptrigs.nut` |
| Anti-rush (portedAntiRushPlugin) | SilverShot (Silvers) | [AlliedModders t=322392](https://forums.alliedmods.net/showthread.php?t=322392), [SilvDev/Anti_Rush](https://github.com/SilvDev/Anti_Rush) | Port a VScript de Anti-Rush 1.26 en `atfunc.nut:683`. Teletransportes apagados por defecto; distancias de este mod 1810/990 |
| Custom Weapons Example y Custom Scripted Weapon Guide | [Rectus](https://steamcommunity.com/id/rectus) | [GitHub](https://github.com/Rectus/l4d2-vscripts), [Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=638790000); [Custom Scripted Weapon Guide](https://www.gamemaps.com/guide/178) | Base de `custom_weapon_controller.nut`, `custom_weapon_controller_firebreath.nut`, `custom_riotshield.nut` y `custom_barnacle.nut` |
| Lockdown System | cravenge, Harry | [AlliedModders t=281305](https://forums.alliedmods.net/showthread.php?t=281305) | El balanceador cambia sus convars; el plugin no está en este repositorio |
| Mutant Tanks | Psyk0tik (Crasher_3637) | [AlliedModders t=302140](https://forums.alliedmods.net/showthread.php?t=302140) | El balanceador cambia mt_pluginenabled |
| Psychotic Witch | Mortiegama | [AlliedModders](https://forums.alliedmods.net/showthread.php?p=2107926#post2107926) | Convars l4d_pwm_* |
| Nauseating Boomer | Mortiegama | [AlliedModders](https://forums.alliedmods.net/showthread.php?p=2094483#post2094483) | Convar l4d_nbm_bileblast |
| Special Infected Ability | raziEiL [disawar1] | [Steam](http://steamcommunity.com/id/raziEiL) | Convar l4d_si_ability_enabled |
| Charger Damage | Tabun | Hilo canónico sin confirmar | Convars charger_dmg_* |
| Spawn Uncommons | AtomicStryker | [AlliedModders](http://forums.alliedmods.net/showthread.php?p=993523) | Convars l4d2_spawn_uncommons_* |
| Shot Warns Common | Mart | [AlliedModders t=329613](https://forums.alliedmods.net/showthread.php?t=329613) | Convars l4d_shot_warns_common_* |
| Balancer HP Special Infected | z☣; editado ligeramente por mac | Hilo canónico sin confirmar | Convars balancer_hp_* |
| superBoss | Pan Xiaohai | Hilo canónico sin confirmar | Convars l4d_super_HPmultiple_* |
| Scuffle | Lux y Victor «NgBUCKWANGS» Gonzalez | [LuxLuma/Scuffle](https://github.com/LuxLuma/Scuffle) | Convar scuffle_duration |
| Melee Spawn Control | V10 | [AlliedModders t=222535](https://forums.alliedmods.net/showthread.php?t=222535) | Citado en config.nut:296-297 |
| Speedrunner Tools (skipIntro) | シェイディ♑ Constantin Horoshawin | [Workshop 510955402](https://steamcommunity.com/sharedfiles/filedetails/?id=510955402) | Crédito dentro de modifydirector.nut:2137 |
| Romero Mod | xaroth8088 | sin confirmar | Crédito comentado en `modifydirector.nut:1919-1921` |
| VScript, scripts de Director y de mapas | Valve | [L4D2 VScripts](https://developer.valvesoftware.com/wiki/L4D2_Vscripts) | Left 4 Dead 2 y su framework de VScript; `director_base.nut`, scripts de eventos y finales usados como base, y referencia del [Manual de VScript](#manual-de-vscript) |
| showplayers.nut | Un mod de China | XYGamers (no disponible) | HUD de contadores y avisos de la partida |
| [L4D & L4D2] Witch Damage - Block Insta-Kill (1.6) [29-Aug-2022] | SilverShot (Silvers) | [AlliedModders, enlace indicado por Jeremy](https://forums.alliedmods.net/showthread.php?p=2667165); [hilo del plugin, t=318712](https://forums.alliedmods.net/showthread.php?t=318712); [SilvDev/Various_Scripts_Collection](https://github.com/SilvDev/Various_Scripts_Collection/blob/HEAD/l4d_witch_damage.sp) | Convar `l4d_witch_damage_scale`, que el balanceador modifica |
| VSLib Developer Guide - Notifications | [Rayman1103](https://steamcommunity.com/id/Rayman1103) | [GameMaps](https://www.gamemaps.com/guide/24) | Guía de referencia de VSLib |
| [L4D2] vscripts2020-07-16 | c_d..0g C_D.og | [XYGamers](http://www.xygamers.com/forum.php?mod=viewthread&tid=25602) (no disponible) | Crédito del README original; uso exacto en el código: sin confirmar |
| Left 4 Dead 2 VScript Framework's Processes — Map Scripts Loading | Valve | [Google Slides](https://docs.google.com/presentation/d/1PBdTVsN-MFRWECDb34QjfbWi52OBjxzUkRflozJiZyI/edit?usp=sharing) | Presentación de referencia sobre la carga de scripts por mapa |
| Finales y eventos de Valve en `amap.nut` | Valve | [L4D2 VScripts](https://developer.valvesoftware.com/wiki/L4D2_Vscripts) | Scripts de finales y de eventos de Valve, incluidos los de Streets, adaptados en este repositorio |

Nota: Biblia solo hay una, la de nuestro Señor Jesucristo; por eso este documento se llama Manual de VScript.
