# Estado de desarrollo · 22 de diciembre de 2026

## Nahu jugable en el repositorio

Nahu ya está en el selector con Rebaje, ¿Qué pasó, Pedro?, Al corte y el gesto de acelerar. El [README](README.md#especiales-de-nahu) incluye los controles. El ZIP v5 corresponde a la etapa anterior.

En una copia limpia con Godot 4.5.1 se verificaron la importación y el arranque sin interfaz. Pasaron las pruebas suite, low, tech, ari, nahu, input y matches. Las de Nahu completaron 1644 verificaciones sin fallos.

### Diseño inicial de Nahu

[Nahu · ¿Qué pasó, Pedro?](characters/Nahu/aprobado.png) · [Dirección visual](characters/Nahu/README.md). Se aprobó el rostro de la versión 3 y el vestuario de moto deportiva de la versión 4. La copia aprobada se cotejó con el póster v4 mediante SHA-256. Se prepararon [tres propuestas de combate](characters/Nahu/combate.md) antes de implementar al personaje.

## Versión 5 · Ari, el Ricotero

[Selector](capturas/55-selector-ari.png) · [Riff](capturas/57-riff.png) · [Headbanging](capturas/60-headbanging.png) · [Salamazo](capturas/63-salamazo.png) · [Voladora](capturas/66-voladora.png)

Ari mide 1,80 m y tiene 43 poses, carrera, zancadas, rodillazo, voladora a dos pies y tres especiales. Los dos puestos se eligen por separado entre los tres personajes. El selector, las entradas, la CPU, los efectos y el visor usan la identidad del luchador independientemente del lado. Esc en pausa revierte cambios y Enter inicia la nueva pelea.

- En Godot 4.5.1 pasaron 88 comprobaciones generales, 410 de ataques bajos y poses, 288 de Facu, 814 de Ari y 39 de entradas. Las 36 partidas de integración terminaron y reiniciaron la revancha con la pareja correcta. Cubren las seis parejas ordenadas, ambos escenarios y los tres modos. Los controles de mando se probaron con eventos simulados. No había mandos físicos conectados.
- [Balance de CPU](pruebas/v5-salto.txt). Ari ganó 174 de 360 partidas contra Facu y 202 de 360 contra Joaco. Faltan partidas humanas para valorar el ritmo y la dificultad de los agarres.
- [Verificación del paquete](pruebas/v5-hashes.txt). Tanto el ejecutable de Windows como la copia extraída del ZIP cargaron las 154 imágenes del plantel y cerraron con código 0 tras 120 cuadros sin ventana. Los cinco archivos extraídos coincidieron por SHA-256. El ZIP incluye el ejecutable, los controles y tres archivos de licencias. El juego todavía no tiene audio.

## Versión 4 · Facu

[Video](capturas/Facu-v4.mp4) · [Integración](pruebas/v4-integracion.txt) · [Balance](pruebas/v4-final.txt) · [Paquete](pruebas/v4-hashes.txt)

Facu recibió Puño electromagnético, Glitch Dash y Overclock, seis poses nuevas y efectos de desplazamiento y réplica. Con la energía llena, la secuencia probada de Overclock, Glitch Dash, F, V, G y Q permite diez impactos. En el último ensayo automatizado ganó 177 de 360 partidas frente a Joaco.

## Versión 3 · Barridas, ganchos y Paciencia

[Controles](README.md) · [Barrida](capturas/28-barrida-facu.png) · [Gancho](capturas/33-gancho-joaco.png) · [Paciencia](capturas/34-paciencia.png) · [Hombrazo](capturas/36-hombrazo.png) · [Cámara fija](capturas/37-camara-fija.png)

Facu y Joaco ganaron dos barridas y un gancho al agacharse. Joaco tiene un tercer poder, Se me acabó la paciencia, disponible con R contra la CPU, O como J2 y RT con mando. Es una respuesta a ataques físicos de frente. La guardia baja detiene barridas. La CPU puede usar estas opciones. Las dos arenas conservan escala y posición durante el salto. El efecto de vibración de impacto y el zoom manual del visor se mantienen.

Se añadieron 18 dibujos originales con referencia a los diseños aprobados. El visor F7 recorre 48 poses de Facu y 54 de Joaco. La interfaz se dibuja detrás de los luchadores para que el salto no quede recortado. En el punto más alto, la figura puede tapar momentáneamente una parte del marcador.

- [Integración](pruebas/v3-integracion.txt). Pasaron las 404 comprobaciones específicas de ataques y poses, las 97 de regresión corta, los controles simulados y las seis partidas con revancha. Se verificaron 65 pasos de salto en cada escenario con transformaciones constantes. Se probaron giros, esquinas, guardia baja, evasión, gancho temprano y tardío, interrupciones, reuso y salida de la contra. Falta probar los mandos físicos.
- [Balance final](pruebas/v3-120.txt). La batería larga de 421 comprobaciones incluye 360 peleas. Facu ganó 174 y Joaco 186. Con [147 de daño](pruebas/v3-147.txt), Joaco había ganado 195. Se eligió 120 y se conservaron los 20 ticks de ventana. Los resultados automatizados requieren contraste con personas.
- [Rendimiento](pruebas/v3-perf.txt). En la misma RTX 3070 Ti a 1080p, 600 cuadros sin sincronización vertical por fondo, el percentil 95 fue 3,099 ms en Ranelagh y 2,718 ms en Práctica.
- [Verificación del paquete](pruebas/v3-hashes.txt). La copia extraída del ZIP local coincidió con el ejecutable, cargó los 104 recursos de personajes y cerró con código 0 tras 120 cuadros. Las partidas automatizadas se probaron con el proyecto de Godot.

Próximo paso sugerido para pruebas humanas con dos mandos. Comprobar si la guardia baja se entiende al primer intento y si el hombrazo recompensa la anticipación sin frenar demasiado el ataque.

## Versión 2 · Ranelagh

[Cómo jugar y compilar](README.md) · [Menú](capturas/22-menu-ranelagh.png) · [Pelea](capturas/23-ranelagh.png) · [Salto](capturas/25-ranelagh-salto.png)

Ranelagh es el fondo inicial y la sala previa se llama Práctica. Se cambia con Tab, X de mando o clic en el nombre. La pausa muestra el cambio y Enter reinicia. Esc cancela la previsualización. F5 y la revancha conservan el escenario. La selección dura la sesión. La ilustración original adapta la foto del usuario, con el cartel RANELAGH en una pasarela y una calle horizontal en el paso a nivel.

Se ejecutaron 97 comprobaciones del núcleo sin fallos, pruebas de selección, pausa y cancelación con eventos simulados y seis partidas completas con revancha, una por escenario y modo. Los resultados con las mismas semillas fueron idénticos en ambos fondos. Registro local de `pruebas/ranelagh-compilacion.log`. No se conectaron mandos físicos. Se revisaron las capturas 22 a 27 y el encuadre en tierra y en salto. La copia extraída del ZIP coincide con el ejecutable de build, cargó la textura de Ranelagh y terminó con código 0 tras 120 cuadros. Registro del paquete local de `pruebas/ranelagh-zip.log` y [sumas](pruebas/ranelagh-hashes.txt).

En 600 cuadros por escenario, a 1920 × 1080 fuera de pantalla y sin sincronización vertical, el percentil 95 fue 2,445 ms en [Ranelagh](pruebas/ranelagh-perf.txt) y 1,984 ms en [Práctica](pruebas/practica-perf.txt) sobre RTX 3070 Ti. Falta la evaluación humana de contraste durante partidas y el control con mandos reales.

## Historial de la primera entrega

**Primera entrega jugable.** [Instrucciones](README.md) · [Proyecto editable](game/project.godot) · [Guía](README.md)

El nombre de trabajo es **A Mano Limpia**. Incluye solo la sala de entrenamiento, los dos personajes aprobados, combate local y contra CPU con tres dificultades, dos rondas ganadas para decidir la partida, revancha, pausa, mapa de controles, visor y depuración. Funcionan Rayo digital, Sobrecarga, Error 404, Captura y patada y Trago de cerveza. Las [siete propuestas pendientes](CHARACTER_DESIGN.md) no están activas.

## Evidencias

- **Arte.** 42 dibujos por personaje en siete hojas y dos retratos de interfaz. Las hojas modelo se encuentran en characters. Se inspeccionaron los recortes y las [21 capturas reales](capturas/) de 1920 × 1080, generadas mediante secuencias de prueba con el renderizador del juego. Se ajustaron el menú, la separación de los indicadores, el encuadre del salto, la trayectoria desde la mano y la apertura de la esfera.
- **Combate.** [421 comprobaciones sin fallos](pruebas/final-1110.txt), incluidas 360 partidas completas CPU contra CPU con semillas fijas y 61 comprobaciones dirigidas. Se probaron bloqueo y salto, fallos a distancia, ambos sentidos, esquinas, inversión de lados, interrupción, duración de Error 404, exclusión de acumulación, entrada anticipada y vencida, tiempo agotado, empate, limpieza y reinicio. El ensayo de interrupción de la captura ya iniciada inyecta un impacto en el simulador. Los demás ensayos de lanzamiento usan comandos.
- **Balance.** [Antes](pruebas/base-1080.txt), Facu ganó 64, 72 y 67 de 120 partidas por nivel. Con 1.110 de vida para Joaco ganó 63, 60 y 62. Hubo 1.010 capturas iniciadas y la cadena más larga registrada fue de cinco impactos en la muestra final. No se observó un estado de control permanente en esa muestra. No es una prueba exhaustiva. Ver [cambios y parámetros](COMBAT_SYSTEM.md).
- **Integración.** Los ensayos de teclado generaron eventos de Godot para ambos jugadores. Una partida por modo y sus respectivas revanchas terminaron correctamente. Marcadores Facu vs. CPU 2–0, CPU vs. Joaco 0–2 y local 1–2. Se probaron también la ayuda, congelación, avance por tick, visor y reinicio. Dos identificadores virtuales inyectados permitieron comprobar LB y Y por separado. No había mandos físicos conectados. Ver registro de compilación local de `pruebas/compilacion.log`.
- **Rendimiento medido.** Godot 4.5.1 Compatibility, RTX 3070 Ti, 1920 × 1080, ventana fuera del área visible, sin sincronización vertical. Tras 140 cuadros de calentamiento se midieron 600 cuadros con combate automático. Mediana de 1,712 ms, percentil 95 de 2,615 ms, máximo de 3,653 ms. [Registro](pruebas/perf.txt). El ensayo avanza un tick por cuadro para medir capacidad de procesamiento. La partida normal usa física fija a 60 Hz. La medición no certifica presentación en monitor, latencia del teclado ni rendimiento en otros equipos.
- **Entrega.** El EXE de 64 bits con recursos incorporados se ejecutó durante 150 cuadros y cerró con código 0. La copia extraída del ZIP coincidió byte a byte según las [sumas SHA-256](pruebas/hashes.txt), arrancó en una carpeta aparte, cargó los 86 recursos de imagen y cerró con código 0 tras 120 cuadros. Ver registro del ZIP local de `pruebas/zip.log`. Las partidas automatizadas se ejecutaron con el proyecto en Godot, no desde el binario empaquetado.

## Qué falta

La prueba prioritaria es una partida humana con dos mandos y otra con teclado compartido para comprobar zonas muertas, gatillos, latencia y combinaciones de teclas simultáneas. Conviene revisar la lectura de la preparación del rayo a media distancia y si 120 ticks de Error 404 se sienten justos.

Los dibujos son poses clave con cambios discretos. Persisten pequeñas diferencias entre cuadros y la inversión de accesorios al cambiar de lado. El visor reproduce la colección de dibujos y todavía no compara dos versiones ni edita clips. La inspección de ataques con sus cajas se hace durante la pelea. La distribución de botones es fija. No hay audio, agarre normal, esquiva con botón propio, definitivas, escenarios de barrio ni los cinco luchadores futuros en esta fase.

**Siguiente paso de contenido.** Ranelagh quedó integrado en la versión 2 conservando la sala de referencia. Mantener abiertas las decisiones de poderes hasta recibir su elección.
