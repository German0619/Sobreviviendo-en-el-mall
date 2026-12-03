# Traducción fuera del juego (fase T7)

Textos para pegar en el **Creator Dashboard** (create.roblox.com → tu experiencia → *Localization*).
El idioma original sigue siendo **español**; añade **Inglés (en-us)**, **Portugués (Brasil, pt-br)**, **Italiano (it-it)** y **Ruso (ru-ru)**.
Italiano y ruso están en la sección 6, con las mismas filas que las tablas de arriba.

> **Estado (2026-12-02): ya cargado por API** (Open Cloud, game-internationalization) en inglés, portugués, italiano y ruso:
> - Nombre y descripción de los **10 productos** y los **7 pases**, traducidos desde los textos en español que tienen en el Dashboard (más largos que los de estas tablas, que eran una propuesta).
> - **Nombre del juego** («Sobreviviendo en el mall» → Surviving the Mall / Sobrevivendo no Shopping / Sopravvivere al centro commerciale / Выжить в торговом центре).
> - **Descripción del juego** en inglés, portugués, italiano y ruso (versión ampliada con jefes y modo pesadilla).
> - **Falta (a mano):** pegar la descripción en español, que es el idioma original, en *Configuración → Descripción* del Dashboard. La API no la deja cambiar sin el permiso `universe.place:write`. Texto:
>   «Cooperativo de terror y supervivencia. Eres el conserje del turno de noche de Plaza Luna: haz las tareas antes de las 6 AM, no te separes del grupo y escóndete de lo que se mueve en la oscuridad. Elige clase, mejora tu equipo, enfréntate a los jefes y descubre qué le pasó al antiguo vigilante. ¿Llegaste a la noche 10? Prueba el modo pesadilla.»
> - Los demás idiomas (alemán, francés, japonés...) siguen con la traducción automática de Roblox.

> Los nombres de pases y productos salen de `Config.GamePassInfo` y de los comentarios de `Config.DevProducts`.
> Si en la web tienen otro nombre, adapta estos textos al que tengan.
> El mensaje de la invitación a amigos ya va traducido dentro del juego (no hay que hacer nada en la web).

## 1. Experiencia (Localization → Game Information)

| | Español (original) | English | Português (Brasil) |
|---|---|---|---|
| **Nombre** | Sobreviviendo en el centro comercial | Surviving the Mall | Sobrevivendo no Shopping |
| **Descripción** | Cooperativo de terror y supervivencia. Eres el conserje del turno de noche de Plaza Luna: haz las tareas antes de las 6 AM, no te separes del grupo y escóndete de lo que se mueve en la oscuridad. Elige clase, mejora tu equipo y descubre qué le pasó al antiguo vigilante. | Co-op survival horror. You're the night-shift janitor at Plaza Luna: finish your tasks before 6 AM, stick with your group and hide from whatever moves in the dark. Pick a class, upgrade your gear and find out what happened to the old night guard. | Terror cooperativo de sobrevivência. Você é o zelador do turno da noite da Plaza Luna: faça suas tarefas antes das 6 da manhã, não se separe do grupo e esconda-se do que se move no escuro. Escolha uma classe, melhore seu equipamento e descubra o que aconteceu com o antigo vigia. |

(La descripción en español es una propuesta: usa la que ya tengas y traduce de ahí si prefieres.)

## 2. Pases de juego (Monetization → Passes → cada pase → Localization)

| Pase | Español | English | Português (Brasil) |
|---|---|---|---|
| DoubleMoney | **x2 Billetes** — Cobras el doble cada noche, en todas tus partidas. | **x2 Bills** — You earn double every night, in all your games. | **x2 Notas** — Você ganha o dobro a cada noite, em todas as suas partidas. |
| PremiumFlashlight | **Linterna Premium** — Empiezas cada vida con la Linterna Pro, con un haz dorado. | **Premium Flashlight** — You start every life with the Pro Flashlight, with a golden beam. | **Lanterna Premium** — Você começa cada vida com a Lanterna Pro, com um feixe dourado. |
| VIP | **VIP** — 50 💎 gratis cada día, ruleta 20% más barata, [VIP] en el chat y nombre dorado. | **VIP** — 50 💎 free every day, 20% cheaper roulette, [VIP] in chat and a golden name. | **VIP** — 50 💎 grátis por dia, roleta 20% mais barata, [VIP] no chat e nome dourado. |
| InfiniteTaser | **Taser infinito** — El taser que compres en el mall no se gasta nunca. Mismo efecto y enfriamiento. | **Infinite Taser** — The taser you buy in the mall never wears out. Same effect and cooldown. | **Taser infinito** — O taser que você comprar no shopping nunca se gasta. Mesmo efeito e recarga. |
| Fumigator | **Fumigador de entidades** — Una vez por noche, fumiga a un enemigo de cerca: desaparecen todos los de su tipo durante 60 s. No sirve con jefes. | **Entity Fumigator** — Once per night, fumigate an enemy up close: all of its kind disappear for 60 s. Doesn't work on bosses. | **Fumigador de entidades** — Uma vez por noite, fumigue um inimigo de perto: todos do mesmo tipo somem por 60 s. Não funciona com chefes. |
| Pistol | **Pistola** — Empiezas cada noche con una pistola de 12 balas. Apunta con la mirilla: mata a los enemigos (no a los jefes ni a la Estatua). | **Pistol** — You start every night with a 12-bullet pistol. Aim with the crosshair: it kills enemies (not bosses or the Statue). | **Pistola** — Você começa cada noite com uma pistola de 12 balas. Mire: ela mata os inimigos (não os chefes nem a Estátua). |
| Shotgun | **Escopeta** — Empiezas cada noche con una escopeta de 6 cartuchos. Corto alcance: da a todos los de su mirilla circular con el triple de daño que la pistola. | **Shotgun** — You start every night with a 6-shell shotgun. Short range: hits everyone in its circular crosshair for triple the pistol's damage. | **Escopeta** — Você começa cada noite com uma escopeta de 6 cartuchos. Curto alcance: acerta todos na mira circular com o triplo do dano da pistola. |

## 3. Productos (Monetization → Developer Products → cada producto → Localization)

| Producto | Español | English | Português (Brasil) |
|---|---|---|---|
| Revive (25 R$) | **Revivir** — Revive al instante (a ti o a un compañero). | **Revive** — Revive instantly (yourself or a teammate). | **Reviver** — Reviva na hora (você ou um colega). |
| ClassSlot (99 R$) | **Slot de clase extra** — Un slot más para guardar otra clase. | **Extra class slot** — One more slot to store another class. | **Slot de classe extra** — Mais um slot para guardar outra classe. |
| PremiumSoda (15 R$) | **Soda a elección** — Elige el efecto de la soda. | **Soda of your choice** — Pick the soda's effect. | **Refri à escolha** — Escolha o efeito do refri. |
| LuckySpin (49 R$) | **Tiro afortunado** — Un giro con clase Épica o superior garantizada. | **Lucky shot** — One spin with a guaranteed Epic or better class. | **Tiro da sorte** — Um giro com classe Épica ou superior garantida. |
| TaserRecharge (15 R$) | **Recarga de taser** — +10 usos para el taser que llevas. | **Taser recharge** — +10 uses for the taser you carry. | **Recarga de taser** — +10 usos para o taser que você leva. |
| CosmeticSpin (79 R$) | **Giro de skins** — Un giro de la ruleta de skins. | **Skin spin** — One spin of the skin roulette. | **Giro de skins** — Um giro da roleta de skins. |
| PermanentReset (99 R$) | **Reiniciar mejoras** — Reinicia tus mejoras permanentes y recupera lo gastado en puntos. | **Reset upgrades** — Resets your permanent upgrades and refunds what you spent as points. | **Reiniciar melhorias** — Reinicia suas melhorias permanentes e devolve o que você gastou em pontos. |
| Diamantes 100 (49 R$) | **100 diamantes** — Para la ruleta de clases. | **100 diamonds** — For the class roulette. | **100 diamantes** — Para a roleta de classes. |
| Diamantes 550 (199 R$) | **550 diamantes** — Para la ruleta de clases. | **550 diamonds** — For the class roulette. | **550 diamantes** — Para a roleta de classes. |
| Diamantes 1200 (399 R$) | **1200 diamantes** — Para la ruleta de clases. | **1200 diamonds** — For the class roulette. | **1200 diamantes** — Para a roleta de classes. |

## 4. Icono y miniaturas

El icono y las miniaturas se suben por idioma en *Localization → Game Information → Icon / Thumbnails*.
Si llevan texto escrito, hay que hacer una versión por idioma (inglés, portugués, italiano y ruso); si no llevan texto, vale la misma imagen.

## 5. Después de pegar

1. En *Localization → Settings*, activa **Inglés**, **Portugués (Brasil)**, **Italiano** y **Ruso** como idiomas admitidos.
2. Comprueba en la ficha pública de la experiencia (cambiando el idioma de tu cuenta o con el selector de idioma de la web) que el nombre y la descripción salen traducidos.

## 6. Italiano y ruso

### Experiencia

| | Italiano | Русский |
|---|---|---|
| **Nombre** | Sopravvivere al centro commerciale | Выжить в торговом центре |
| **Descripción** | Survival horror cooperativo. Sei il custode del turno di notte di Plaza Luna: completa i compiti prima delle 6 del mattino, resta con il tuo gruppo e nasconditi da ciò che si muove nel buio. Scegli una classe, potenzia la tua attrezzatura e scopri cosa è successo al vecchio guardiano. | Кооперативный хоррор на выживание. Ты уборщик ночной смены в Plaza Luna: выполни задачи до 6 утра, держись группы и прячься от того, что движется в темноте. Выбери класс, улучши снаряжение и узнай, что случилось со старым сторожем. |

### Pases de juego

| Pase | Italiano | Русский |
|---|---|---|
| DoubleMoney | **x2 Banconote** — Guadagni il doppio ogni notte, in tutte le tue partite. | **x2 Купюры** — Получаешь вдвое больше каждую ночь, во всех играх. |
| PremiumFlashlight | **Torcia Premium** — Inizi ogni vita con la Torcia Pro, con un fascio dorato. | **Премиум-фонарик** — Каждую жизнь начинаешь с Фонариком Pro с золотым лучом. |
| VIP | **VIP** — 50 💎 gratis ogni giorno, ruota più economica del 20%, [VIP] in chat e nome dorato. | **VIP** — 50 💎 бесплатно каждый день, рулетка дешевле на 20%, [VIP] в чате и золотое имя. |
| InfiniteTaser | **Taser infinito** — Il taser che compri nel centro commerciale non si consuma mai. Stesso effetto e tempo di ricarica. | **Бесконечный тазер** — Тазер, купленный в торговом центре, никогда не изнашивается. Тот же эффект и перезарядка. |
| Fumigator | **Disinfestatore di entità** — Una volta a notte, disinfesta un nemico da vicino: spariscono tutti quelli del suo tipo per 60 s. Non funziona con i boss. | **Фумигатор существ** — Раз за ночь обработай врага вблизи: все враги этого вида исчезают на 60 с. На боссов не действует. |
| Pistol | **Pistola** — Inizi ogni notte con una pistola da 12 proiettili. Mira con il mirino: uccide i nemici (non i boss né la Statua). | **Пистолет** — Каждую ночь начинаешь с пистолетом на 12 патронов. Целься прицелом: убивает врагов (но не боссов и не Статую). |
| Shotgun | **Fucile a pompa** — Inizi ogni notte con un fucile a pompa da 6 cartucce. Corto raggio: colpisce tutti quelli nel suo mirino circolare con il triplo dei danni della pistola. | **Дробовик** — Каждую ночь начинаешь с дробовиком на 6 патронов. Малая дальность: попадает во всех в круглом прицеле с тройным уроном пистолета. |

### Productos

| Producto | Italiano | Русский |
|---|---|---|
| Revive (25 R$) | **Rianimazione** — Rianima all'istante (te o un compagno). | **Возрождение** — Мгновенное возрождение (тебя или напарника). |
| ClassSlot (99 R$) | **Slot di classe extra** — Un altro slot per conservare un'altra classe. | **Доп. слот класса** — Ещё один слот для другого класса. |
| PremiumSoda (15 R$) | **Bibita a scelta** — Scegli l'effetto della bibita. | **Газировка на выбор** — Выбери эффект газировки. |
| LuckySpin (49 R$) | **Tiro fortunato** — Un giro con classe Epica o superiore garantita. | **Счастливый бросок** — Вращение с гарантированным Эпическим классом или выше. |
| TaserRecharge (15 R$) | **Ricarica taser** — +10 usi per il taser che hai. | **Перезарядка тазера** — +10 использований для твоего тазера. |
| CosmeticSpin (79 R$) | **Giro skin** — Un giro della ruota delle skin. | **Вращение скинов** — Одно вращение рулетки скинов. |
| PermanentReset (99 R$) | **Azzera potenziamenti** — Azzera i tuoi potenziamenti permanenti e recupera quanto speso in punti. | **Сброс улучшений** — Сбрасывает постоянные улучшения и возвращает потраченное очками. |
| Diamantes 100 (49 R$) | **100 diamanti** — Per la ruota delle classi. | **100 алмазов** — Для рулетки классов. |
| Diamantes 550 (199 R$) | **550 diamanti** — Per la ruota delle classi. | **550 алмазов** — Для рулетки классов. |
| Diamantes 1200 (399 R$) | **1200 diamanti** — Per la ruota delle classi. | **1200 алмазов** — Для рулетки классов. |
