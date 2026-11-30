# Sobreviviendo en el Mall

Juego de **terror y supervivencia cooperativo para Roblox** (1 a 5 jugadores). Los jugadores son **conserjes del turno de noche** de un centro comercial: tienen que cumplir tareas que van apareciendo (reparar luces, limpiar derrames, sacar la basura…) mientras sobreviven a entidades que rondan el mall. Cada noche es más difícil, y al final de cada una se cobra un pago para mejorar al personaje.

- **Motor:** Roblox (Luau, `--!strict` en los módulos compartidos).
- **Flujo de trabajo:** [Rojo](https://rojo.space) 7.7.1 (gestionado con Aftman) + VS Code. El código vive en archivos `.luau`; el mapa se modela en Roblox Studio.
- **Idioma del juego y del código:** español.
- **Estado actual:** fases 1 a 4 de 10 implementadas (la 4 falta probarla). Hay un mall de prueba generado por código mientras no existe el mapa real.

---

## 1. Cómo se juega (bucle principal)

```
Waiting → Preparación (30 s) → Noche 12 AM → 6 AM (~9 min) → Resultados (10 s) → Mejoras (30 s) → siguiente noche
                                        └─ si caen todos → unos segundos para revivir con Robux → GameOver → nueva partida en la noche 1
```

1. **Preparación:** aparecen los personajes (no reaparecen solos: `CharacterAutoLoads = false`).
2. **Noche:** el reloj avanza de 12 AM a 6 AM. Surgen misiones con tiempo límite y los enemigos patrullan y cazan.
3. **Resultados:** cada jugador recibe su pago: `100 + 25 × (noche − 1) + recompensas de misiones + 75 si sigue vivo` (+15 % con la clase Ahorrador).
4. **Mejoras:** se gastan los billetes en estadísticas, en la tienda o en máquinas de sodas.
5. Quien muere durante la noche espera tirado (puede ser revivido) o vuelve en la siguiente noche.

### Controles

| Tecla | Acción |
|---|---|
| WASD / ratón | Moverse (cámara en primera persona) |
| Shift (L3 en mando) | Correr (gasta estamina) |
| F (R1 en mando) | Encender/apagar la linterna (gasta batería) |
| E (mantener) | Interactuar: reparar, limpiar, recoger basura, tienda, máquinas, revivir |
| 1, 2… | Usar objetos (1 = batería, 2 = botiquín) |
| U | Ventana de mejoras (fuera de la noche) |
| C | Ruleta de clases y slots (fuera de la noche; pasará al lobby) |

La vida **no se regenera sola** (se reemplaza el script `Health` de Roblox): solo con botiquines, sodas o entre noches.

---

## 2. Monedas

| Moneda | Duración | Cómo se gana | En qué se gasta |
|---|---|---|---|
| **Billetes ($)** | Por partida (se pierden al acabar o salir) | Pago de cada noche | Mejoras, tienda del mall, sodas |
| **Diamantes** | Permanentes (DataStore) | +100 cada 5 noches sobrevividas, logros, compra con Robux | Ruleta de clases (100 por giro) |

---

## 3. Sistemas

### Misiones emergentes (`MissionService` + `server/Missions/`)
Generador aleatorio con pesos. Cada misión tiene zona, tiempo límite y recompensa (+10 % por noche). Las misiones simultáneas máximas son `min(2 + noche/2, 6)` y salen cada vez más rápido. **Las misiones ignoradas potencian a los enemigos** (+4 % de velocidad por cada fallo; las luces sin reparar hacen más fuerte al Apagón).

| Misión | Estado | Mecánica |
|---|---|---|
| Reparar luces | ✅ | La zona parpadea y se apaga; mantener E en el tablero. Si falla, queda a oscuras toda la noche. |
| Limpiar derrame | ✅ | Mantener E sobre el charco. Si no se limpia, queda marcado como `DirtyArea` (para el futuro Rastro). |
| Sacar la basura | ✅ | Llevar la bolsa al contenedor (`TrashDropoff`). Si mueres con ella, vuelve a su sitio. |
| Reiniciar generador, Cerrar puertas, Reponer tienda | ⏳ | Solo configuradas en `Config.Missions`, sin módulo todavía. |

### Enemigos (`EnemyService` + `src/enemies/`)
Todos son originales, se mueven de forma cinemática (`PivotTo`, sin física) y su lógica es 100 % del servidor. Tienen que **verte un momento antes de perseguirte** (0,6 s; el doble con la clase Sombra) y te buscan unos segundos tras perderte. Cantidad, velocidad y detección escalan con la noche. Se pueden reemplazar los modelos de bloques poniendo plantillas en `ServerStorage.EnemyTemplates`.

| Enemigo | Desde noche | Estado | Comportamiento / contramedida |
|---|---|---|---|
| **Maniquí** | 1 | ✅ | Solo se mueve cuando nadie lo mira. Si su zona está a oscuras hay que alumbrarlo (o tener visión nocturna) para que cuente como “visto”. |
| **Apagón** | 2 | ✅ | Sombra que viaja entre zonas, las apaga y caza dentro de ellas. Alumbrarlo con la linterna lo hace retroceder y, tras ~2,5 s, huir. |
| Eco | 3 | ⏳ | Imitará pasos/voz de un compañero. |
| Rastro | 5 | ⏳ | Perseguirá a quien pise zonas sucias. |
| Vigilante | 7 | ⏳ | Patrulla y “ve” por las cámaras de seguridad. |

### Luz y linterna (`LightService`, `FlashlightService`)
Las zonas se oscurecen por “motivos” acumulables (misión de luces, Apagón…), así varios sistemas no se pisan. La linterna es autoritativa en el servidor: gasta batería y calcula un cono que afecta a los enemigos.

### Estadísticas y mejoras (`PlayerStats`, `RunState`, `UpgradeUI`)
`final = (Base + PorNivel × nivel) × modificador de clase × efectos de soda`. Se publican como atributos del `Player` para el cliente.

| Estadística | Base | Por nivel | Nivel máx. | Coste inicial |
|---|---|---|---|---|
| Vida | 100 | +10 | 10 | 150 $ |
| Estamina | 100 | +12 | 10 | 120 $ |
| Batería (segundos) | 120 | +15 | 10 | 100 $ |
| Velocidad | 14 | +0,5 | 8 | 200 $ |

El coste crece exponencialmente (×1,3–1,45 por nivel). Las mejoras se reinician en cada partida.

### Tienda del mall (`ShopService`, `ShopUI`)
En el mostrador (`ShopCounter`); el servidor valida la distancia. Los objetos son **por vida** (se pierden al morir).
- **Batería** 75 $ — recarga la linterna (máx. 5).
- **Botiquín** 150 $ — cura 50 (máx. 3).
- **Linterna Pro** 1200 $ — haz más amplio y 25 % menos consumo.

### Máquinas expendedoras (`VendingService`)
Una soda activa a la vez; las probabilidades se muestran en la máquina.
- **Soda misteriosa** (50 $): efectos aleatorios positivos o negativos.
- **Soda premium** (250 $): solo positivos.
- Positivos: Turbo (+25 % velocidad), Ojos de gato (visión nocturna), Regeneración, Estamina infinita. Negativos: Pesadez, Visión borrosa, Cansancio.

### Clases, ruleta y slots (`ClassService`, `ClassUI`, `ClassEffects`)
Se obtienen girando una ruleta (100 diamantes). **La clase que sale reemplaza automáticamente la del slot equipado.** 1 slot gratis, hasta 5 comprando con Robux; cada slot nuevo empieza con Conserje.

| Rareza | Clase | Efecto | Probabilidad |
|---|---|---|---|
| Común | Conserje | Equilibrado | 22,5 % |
| Común | Corredor | +10 % velocidad | 20 % |
| Común | Atleta | +30 % estamina | 20 % |
| Rara | Electricista | Repara un 50 % más rápido | 9 % |
| Rara | Guardia | +30 % vida | 9 % |
| Rara | Ahorrador | +15 % de pago | 9 % |
| Épica | Visión nocturna | Ve en la oscuridad | 4,5 % |
| Épica | Médico | Revive gratis a compañeros | 1 % |
| Legendaria | Médium | Ve fantasmas a través de paredes | 2,5 % |
| Legendaria | Sombra | Los enemigos tardan el doble en detectarte | 2,5 % |

### Revivir (`ReviveService`)
Al caer, el cuerpo queda en el suelo con un “+” rojo visible a través de las paredes. Se revive:
- con el **Médico**, gratis (mantener E);
- pagando **Robux** (el propio caído o un compañero);
- con una **ficha de revivir** (compra que llegó cuando ya no se podía usar).

Si caen todos, hay 12 s de gracia para revivir antes del GameOver.

### Datos guardados (`DataService`)
DataStore `PlayerData_v1` con autoguardado cada 120 s, migración de versiones y **bloqueo de sesión** (para el futuro teleport lobby ↔ mall). Solo se guarda lo permanente: diamantes (y cuántos fueron pagados), slots y clases, slot equipado, fichas de revivir, recibos procesados, mejor noche, logros y estadísticas de por vida. Sin acceso a API en Studio se juega con datos por defecto que no se guardan; si la carga falla de verdad, se expulsa al jugador para no sobrescribir sus datos.

Logros: *Primer turno* (noche 1, 50 💎), *Turno largo* (noche 5, 150 💎), *Veterano del turno noche* (noche 10, 300 💎).

### Monetización (`MonetizationService`)
Un único `ProcessReceipt`; cada recibo se entrega una sola vez y se guarda antes de confirmar.
- **Developer Products:** Revivir, Slot de clase, Soda premium, paquetes de diamantes (100 / 550 / 1200).
- **Game Passes:** x2 billetes, linterna premium, VIP.
- **Políticas de Roblox:** probabilidades siempre visibles; si `PolicyService.ArePaidRandomItemsRestricted` es verdadero, el jugador solo puede girar con diamantes ganados jugando.
- ⚠️ Todos los IDs en `Config.DevProducts` / `Config.GamePasses` están en `0` (aún no creados en la web de Roblox).

---

## 4. Arquitectura técnica

- **Servidor autoritativo:** dinero, compras, enemigos, linterna y misiones se deciden en el servidor; el cliente solo hace UI e inputs.
- **Estado replicado por atributos:** `ReplicatedStorage.GameState` (`Phase`, `Night`, `GameHour`, `PhaseEndsAt`) y `GameState.Missions`; atributos en cada `Player` (`Money`, `Battery`, `Alive`, `Downed`, `Item_<id>`, `Flag_<efecto>`, `Perk_<perk>`…).
- **Remotes centralizados** en `shared/Remotes.luau` (el servidor los crea, el cliente los espera).
- **Orden de arranque** (`server/init.server.luau`): `TestMapBuilder` → RunState, LightService, FlashlightService, PlayerStats, ClassService, ReviveService, MonetizationService, ShopService, VendingService, MissionService, EnemyService, NightManager y **DataService al final** (los demás se suscriben antes a `ProfileLoaded`).
- **Cliente:** `init.client.luau` arranca cualquier `ModuleScript` hijo con `Start()`. Toda la interfaz se construye por código con `UIKit`.
- **Todo el balance** vive en `shared/Config.luau`, incluido un bloque `Config.Debug` para pruebas (noche inicial, noches cortas, dinero/diamantes extra en Studio).

### Mapeo de Rojo (`default.project.json`)

| Carpeta | Destino en Roblox |
|---|---|
| `src/shared` | `ReplicatedStorage.Shared` |
| `src/server` | `ServerScriptService.Server` |
| `src/enemies` | `ServerScriptService.Enemies` |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |
| `src/character/Health.server.luau` | `StarterCharacterScripts.Health` |

### Estructura de archivos

```
src/
  shared/    Config, Types, Remotes, GameState, Tags, Signal, Util
  server/    NightManager, MissionService, EnemyService, LightService, FlashlightService,
             PlayerStats, RunState, ShopService, VendingService, ClassService, ReviveService,
             DataService, MonetizationService, TestMapBuilder
    Missions/  Common, FixLights, CleanSpill, TakeOutTrash
  enemies/   Common, Mannequin, Blackout
  client/    HUD, Flashlight, Movement, Items, ShopUI, UpgradeUI, ClassUI, ClassEffects, Effects, UIKit
  character/ Health.server.luau
```

### El mapa y los tags (`shared/Tags.luau`)
El juego encuentra el mapa por tags de `CollectionService`, así que el mall real se puede modelar en Studio sin tocar código:

| Tag | Uso | Atributos |
|---|---|---|
| `MallZone` | Volumen invisible de una zona | `Zone` |
| `MallLight` | Parte con una luz | `Zone` |
| `MissionSpot` | Lugar donde puede salir una misión | `MissionType`, `Zone` |
| `TrashDropoff` | Contenedor de basura | — |
| `EnemySpawn` / `PlayerSpawn` | Puntos de aparición | `EnemyType` (opcional) |
| `DirtyArea` | Lo pone el juego en derrames sin limpiar | — |
| `ShopCounter` | Mostrador de la tienda | — |
| `VendingMachine` | Máquina de sodas | `MachineType` (`Cheap`/`Premium`) |

Mientras no exista el mapa, `TestMapBuilder` construye un mall de 4 zonas (Comida, Tiendas, Bodega y Atrio, donde aparecen los jugadores). Se desactiva solo si hay un `Workspace.Mall` o partes con `MallZone`.

---

## 5. Hoja de ruta

| Fase | Contenido | Estado |
|---|---|---|
| 1 | Base: proyecto Rojo, Config, DataService, PlayerStats | ✅ |
| 2 | MVP: ciclo de noche, 3 misiones, Maniquí y Apagón, pago, HUD, linterna, mapa de prueba | ✅ |
| 3 | Progresión: mejoras, tienda, sodas | ✅ |
| 4 | Clases, ruleta, slots, revivir, detección de enemigos, billetes por partida | ✅ (falta probar) |
| 5 | Defensa activa contra las entidades (destello de linterna, bengalas, señuelos, escondites, puertas, perks defensivos…) | Por diseñar |
| 6 | Lobby multijugador: ruleta y slots, salas públicas/privadas (`ReserveServer` + `MemoryStoreService`), máx. 5 | Pendiente |
| 7 | Eco, Rastro y Vigilante, cada uno con su contramedida; escalado por noche | Pendiente |
| 8 | Monetización: game passes, soda premium, tienda de diamantes, cumplimiento de políticas | Pendiente |
| 9 | Mapa real del mall (Studio con tags o generador más detallado) | Pendiente |
| 10 | Pulido: sonido, ambientación, balance, pruebas multijugador | Pendiente |

### Pendientes fuera del código
- Modelar el mall en Studio con los tags, iluminación y animaciones.
- Crear los Developer Products y Game Passes en la web de Roblox y poner los IDs en `Config`.
- Instalar Rojo (extensión de VS Code + plugin de Studio).

### Cómo probar
- `rojo serve` y conectar el plugin en Studio; Play Solo o Test con 2–5 jugadores.
- Comprobar una noche completa: aparecen y se completan misiones, los enemigos persiguen y se paga al terminar.
- Consola sin errores; persistencia (salir y volver a entrar) con *Enable Studio Access to API Services*.
- Para acelerar pruebas, usar `Config.Debug` (por ejemplo `StartNight = 2` para ver al Apagón o `NightSecondsOverride = 120`).

---

## 6. Detalles a tener en cuenta
- El comentario de `EnemyService.luau` dice que el resto de enemigos llega “en la Fase 6”, pero según el plan es la **Fase 7**.
- El comentario de `ShopService.luau` dice que el dinero gastado “se descuenta de los datos guardados”, pero desde la Fase 4 los billetes son por partida (`RunState`) y ya no se guardan.
- El diseño original está en `plan sobreviviendo en el mall.txt`; este documento resume ese plan junto con lo que hay realmente implementado.
