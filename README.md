# A Mano Limpia | Facu · Joaco · Ari · Nahu

**Nahu ya se puede jugar en la versión del repositorio.** Se suma a Facu, Joaco y Ari con tres especiales y un gesto de aceleración. El ZIP de Windows x64 de la versión 5 incluye a Facu, Joaco y Ari. El juego funciona sin conexión, sin instalar Godot y sin cuentas. Esta versión todavía no tiene audio.

**Para jugar desde el repositorio**, importá [game/project.godot](game/project.godot) en [Godot 4.5.1 estándar](https://github.com/godotengine/godot/releases/tag/4.5.1-stable) y presioná F5. Si compilaste esta versión para Windows, abrí `build/A Mano Limpia.exe`.

**Para jugar con Nahu contra Joaco, pulsá A y después Enter en el menú inicial.** Para elegir a Ari contra Joaco, pulsá D y después Enter. A/D cambia al de la izquierda y J/K al de la derecha. También sirven LB y RB o un clic en cada nombre. Los luchadores deben ser distintos. Con ← y → elegís quién enfrenta a la CPU o si juegan dos personas. Con ↑ y ↓ cambiás la dificultad. **Tab** alterna entre **Ranelagh** y **Práctica**. También podés hacer clic sobre el nombre del escenario o usar X del mando. Enter inicia. En pausa, Enter reinicia con la selección y Esc vuelve a la pelea sin aplicar cambios. Gana quien se lleva dos rondas de 99 segundos. Enter en la pantalla final pide revancha. Esc vuelve al selector. El ejecutable local no tiene firma comercial.

![Salamazo de Ari](capturas/63-salamazo.png)

[Selector](capturas/55-selector-ari.png) · [Controles](capturas/56-ayuda-ari.png) · [Riff infernal](capturas/57-riff.png) · [Headbanging](capturas/60-headbanging.png) · [Voladora](capturas/66-voladora.png)

[Video de los especiales de Facu](capturas/Facu-v4.mp4) · [Codazo](capturas/48-codazo.png) · [Réplica](capturas/52-doble-impacto.png)

## Controles

Contra la CPU usás J1 con cualquiera de los personajes. En local, J1 empieza a la izquierda y J2 a la derecha. Se pueden cruzar. El primer mando conectado comparte J1 con el teclado y el segundo comparte J2. Para mezclar un mando y un teclado, usá el mando para J1 y las teclas de J2.

| Acción | J1 | J2 | Mando tipo Xbox |
|---|---|---|---|
| Moverse | A / D | ← / → | Cruceta o stick izquierdo |
| Saltar / agacharse | W / S | ↑ / ↓ | Arriba / abajo |
| Guardia frontal | Espacio | Shift | LB |
| Puño ligero / fuerte | F / G | J / K | X / Y |
| Patada ligera / fuerte | V / B | N / M | A / B |
| Puño electromagnético / Captura y patada / Riff infernal / Rebaje | Q | U | RB |
| Glitch Dash / Trago de cerveza / Headbanging / ¿Qué pasó, Pedro? | E | I | LT |
| Overclock / Paciencia / Salamazo / Al corte | R | O | RT |
| Gesto de acelerar de Nahu | T | P | Clic en el stick derecho |
| Barrida corta / larga | S + V / B | ↓ + N / M | ↓ + A / B |
| Gancho ascendente | S + G | ↓ + K | ↓ + Y |
| Guardia baja | S + Espacio | ↓ + Shift | ↓ + LB |
| Confirmar / pausa | Enter / Esc | Enter / Esc | A / Start |
| Ayuda | F1 | F1 | Back |

### Especiales de Nahu

[Diseño de Nahu](characters/Nahu/aprobado.png) · [Pruebas de combate](game/tests/nahu.gd)

| J1 · J2 | Especial | Energía | Recarga | Cómo usarlo |
|---|---|---:|---:|---|
| Q · U | Rebaje | 22 | 2,75 s | Tocá una vez para retroceder. Volvé a tocar durante el retroceso para regresar con una patada sin gastar energía extra. Si estás contra la pared, el rival todavía puede alcanzarte. |
| E · I | ¿Qué pasó, Pedro? | 30 | 3,5 s | Tocá para pegar abajo o mantené para pegar por arriba. Si el rival se cubre agachado, mantené el botón para superar su guardia. |
| R · O | Al corte | 46 | 7 s | Nahu se pone el casco, acelera y salta de la moto. El talonazo hace 163 de daño. La moto pasa sin lastimar y el rival puede bloquear el golpe de pie. |

Probá **F → V → E** de cerca. Tocá E en una combinación y mantenela en la siguiente para alternar la altura del último golpe. Con **T** podés hacer el gesto de acelerar. Quedás expuesto mientras dura.

### Especiales de Ari

Mantené la dirección hacia el rival para pasar del paso a la carrera. De cerca, probá **F → V → E**. El gancho corto y el rodillazo te dejan a distancia de agarre. Para el remate con el salame, hacé **F → V → G → R**. Pulsá cada botón cuando conecte el golpe anterior. En el aire, Ari patea con los dos pies.

| Poder | Energía | Recarga | Cómo usarlo |
|---|---:|---:|---|
| Q · Riff infernal | 25 | 3 s | La guitarra lanza una onda violeta. El rival puede saltarla o bloquearla. |
| E · Headbanging | 36 | 5 s | Agarrá al rival de pie y meté tres cabezazos. Atraviesa la guardia alta. El rival puede agacharse o saltar para esquivarlo. |
| R · Salamazo | 45 | 6,5 s | El salame gigante tiene buen alcance y lanza al rival. Si errás, quedás expuesto. |

### Especiales de Facu

| Poder | Energía | Recarga | Cómo usarlo |
|---|---:|---:|---|
| Q · Puño electromagnético | 25 | 2,5 s | Proyectá el guante a media distancia para lanzar a Joaco hacia atrás. Podés rematar un cruzado con Q. |
| E · Glitch Dash | 32 | 5 s | A una distancia de hasta 840 unidades, Facu cruza y pega un codazo. Si no cabe detrás, golpea de frente. Desde más lejos avanza 600 unidades. Si conecta, podés seguir con F. |
| R · Overclock | 40 | 10,5 s | El reloj activa los circuitos durante 5 segundos. Cada golpe que hace daño genera una réplica con un 30 % del daño, redondeado. |

**Probá los tres juntos.** Con la energía llena y Joaco a media distancia, activá R. Esperá a que Facu vuelva a la guardia. Pulsá E y seguí con **F → V → G → Q** al conectar cada golpe original. La cadena completa suma diez impactos si Joaco no la interrumpe. La ronda empieza con 60 de energía, así que primero conviene conectar básicos.

**Para defenderte**, sostené guardia durante el cruce. Facu es vulnerable antes de desaparecer y al reaparecer. Un salto bien anticipado evita el guante y el codazo. Si bloqueás un golpe, Overclock no genera la réplica.

### Técnicas compartidas y defensa de Joaco

**Agachado**, mantené abajo y pulsá una patada para derribar. La ligera sale antes y la fuerte llega más lejos. Saltá o usá guardia baja para defenderte. Abajo y puño fuerte lanza un gancho ascendente que puede interceptar al rival en el aire. El encuadre permanece fijo.

**Se me acabó la paciencia** es el tercer especial de Joaco. Usá R cuando jugás contra la CPU, la letra O como J2 o RT en mando. Cuesta 35 de energía. Si recibís un golpe físico frontal durante la ventana dorada, Joaco responde con un hombrazo. Las barridas y los poderes lo atraviesan.

[Barrida](capturas/28-barrida-facu.png) · [Gancho](capturas/31-gancho-facu.png) · [Hombrazo](capturas/36-hombrazo.png) · [Salto sin zoom](capturas/37-camara-fija.png)

Probá F → V → G → B de cerca, pulsando cada botón una vez al ver el destello de impacto. En el aire, cualquier ataque básico da una patada. Agacharse baja el cuerpo. Para bloquear sostené la guardia mirando al rival. Los números turquesa debajo de la vida muestran energía. Abajo se ven los costos y, después de usar un poder, los segundos de recarga. El cronómetro se detiene durante el impacto.

F11 alterna pantalla completa. F5 reinicia la partida. F2 muestra zonas vulnerables en turquesa y ataques en rojo. F3 congela y reanuda. F4 ejecuta un paso de simulación, incluido el tiempo detenido por impacto. F6 cambia el contraste. F7 abre el visor con 54 poses de Facu, 54 de Joaco, 43 de Ari y 66 de Nahu. Usá ↑ ↓ para cambiar de luchador, ← → para avanzar, Espacio para reproducir el catálogo, Tab para velocidad y + / − para zoom. Esc vuelve.

## Proyecto y pruebas

Abrí [game/project.godot](game/project.godot) con Godot 4.5.1 estándar. El editor, las plantillas, la caché y los paquetes compilados quedan fuera de Git. Para usar el script de Windows, poné el editor portátil y su ejecutable de consola en `tools/` o agregá `godot` al PATH. Extraé `templates/windows_release_x86_64.exe` del paquete oficial de plantillas de la misma versión dentro de `tools/`. Desde la raíz, ejecutá en PowerShell

```powershell
.\tools\compilar.ps1
```

Las imágenes ya están procesadas. Solo para reconstruir los recortes desde las hojas fuente se necesitan Node y las dependencias de tools. Ver [flujo de animación](ANIMATION_PIPELINE.md). Para distribuir la versión de prueba usá el ZIP de Windows con las licencias incluidas. El proyecto editable, referencias, pruebas y documentación quedan por separado.

- [Pruebas y pendientes](DEVELOPMENT_STATUS.md) · [Capturas de la ejecución](capturas/)
- [Reglas y balance](COMBAT_SYSTEM.md) · [Opciones de poderes para elegir](CHARACTER_DESIGN.md)
- [Dirección artística](ART_DIRECTION.md) · [Arquitectura](TECHNICAL_ARCHITECTURE.md)
- [Objetivos](PROJECT_VISION.md) · [Próximas etapas](ROADMAP.md)
