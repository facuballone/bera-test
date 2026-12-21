# A Mano Limpia | Facu vs. Joaco

Versión 3 con barridas, ganchos, Paciencia y cámara fija para Windows x64. El título es de trabajo. El juego funciona sin conexión, sin instalar Godot y sin cuentas.

**Para jugar desde el repositorio**, importá [game/project.godot](game/project.godot) en [Godot 4.5.1 estándar](https://github.com/godotengine/godot/releases/tag/4.5.1-stable) y presioná F5. Si ya tenés la compilación de Windows, abrí `build/A Mano Limpia.exe`.

Elegí con ← y → entre Facu contra CPU, Joaco contra CPU o dos personas. Con ↑ y ↓ cambiás la dificultad. **Tab** alterna entre **Ranelagh** y **Práctica**. También podés hacer clic sobre el nombre o usar X del mando. Enter inicia. En pausa, Enter reinicia en el escenario seleccionado y Esc vuelve a la pelea sin aplicar cambios. Gana quien se lleva dos rondas de 99 segundos. Enter en la pantalla final pide revancha. Esc permite volver al selector. El ejecutable local no tiene firma comercial.

![Ranelagh](capturas/23-ranelagh.png)

[Selector de escenario](capturas/22-menu-ranelagh.png) · [Sala de práctica](capturas/03-guardias.png)

## Controles

Contra la CPU usás J1 con cualquiera de los personajes. En local, J1 es Facu a la izquierda y J2 es Joaco a la derecha. Se pueden cruzar. El primer mando conectado comparte J1 con el teclado y el segundo comparte J2. Para mezclar un mando y un teclado, usá el mando para J1 y las teclas de J2.

| Acción | J1 | J2 | Mando tipo Xbox |
|---|---|---|---|
| Moverse | A / D | ← / → | Cruceta o stick izquierdo |
| Saltar / agacharse | W / S | ↑ / ↓ | Arriba / abajo |
| Guardia frontal | Espacio | Shift | LB |
| Puño ligero / fuerte | F / G | J / K | X / Y |
| Patada ligera / fuerte | V / B | N / M | A / B |
| Rayo digital / Captura y patada | Q | U | RB |
| Sobrecarga / Trago de cerveza | E | I | LT |
| Error 404 / Paciencia | R | O | RT |
| Barrida corta / larga | S + V / B | ↓ + N / M | ↓ + A / B |
| Gancho ascendente | S + G | ↓ + K | ↓ + Y |
| Guardia baja | S + Espacio | ↓ + Shift | ↓ + LB |
| Confirmar / pausa | Enter / Esc | Enter / Esc | A / Start |
| Ayuda | F1 | F1 | Back |

**Agachado**, mantené abajo y pulsá una patada para derribar. La ligera sale antes y la fuerte llega más lejos. Saltá o usá guardia baja para defenderte. Abajo y puño fuerte lanza un gancho ascendente que puede interceptar al rival en el aire. El encuadre permanece fijo.

**Se me acabó la paciencia** es el tercer especial de Joaco. Usá R cuando jugás contra la CPU, la letra O como J2 o RT en mando. Cuesta 35 de energía. Si recibís un golpe físico frontal durante la ventana dorada, Joaco responde con un hombrazo. Las barridas y los poderes lo atraviesan.

[Barrida](capturas/28-barrida-facu.png) · [Gancho](capturas/31-gancho-facu.png) · [Hombrazo](capturas/36-hombrazo.png) · [Salto sin zoom](capturas/37-camara-fija.png)

Probá F → V → G → B de cerca, pulsando cada botón una vez al ver el destello de impacto. En el aire, cualquier ataque básico da una patada. Agacharse baja el cuerpo. Para bloquear sostené la guardia mirando al rival. Los números turquesa debajo de la vida muestran energía. Abajo se ven los costos y, después de usar un poder, los segundos de recarga. El cronómetro se detiene durante el impacto.

F11 alterna pantalla completa. F5 reinicia la partida. F2 muestra zonas vulnerables en turquesa y ataques en rojo. F3 congela y reanuda. F4 ejecuta un paso de simulación, incluido el tiempo detenido por impacto. F6 cambia el contraste. F7 abre el visor con 48 poses de Facu y 54 de Joaco. Usá ↑ ↓ para cambiar de luchador, ← → para avanzar, Espacio para reproducir el catálogo, Tab para velocidad y + / − para zoom. Esc vuelve.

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