# Combate y balance de la versión 3

La referencia editable es [roster.gd](game/core/roster.gd). El combate corre a 60 pasos por segundo. El paso 0 acepta la orden. Un movimiento de inicio 5 puede conectar por primera vez en el paso 5. Los valores de alcance se miden desde el ancla al borde delantero de la caja o hasta el centro del proyectil. La caja del rival también cuenta. Los tiempos están en ticks de simulación activa. Las pausas de impacto suspenden estos contadores.

| Luchador | Acción | Inicio | Activo | Recuperación | Daño | Alcance | Costo | Recarga | Duración del efecto |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Facu | Directo | 5 | 3 | 10 | 43 | 258 | 0 | 0 | — |
| Facu | Cruzado | 10 | 4 | 18 | 88 | 324 | 0 | 0 | — |
| Facu | Frontal | 7 | 4 | 13 | 56 | 283 | 0 | 0 | — |
| Facu | Lateral | 14 | 5 | 24 | 114 | 375 | 0 | 0 | — |
| Facu | Barrida corta | 8 | 4 | 19 | 53 | 300 | 0 | 0 | caída 37 |
| Facu | Barrida larga | 14 | 5 | 26 | 84 | 385 | 0 | 0 | caída 44 |
| Facu | Gancho | 10 | 6 | 29 | 121 | 243 | 0 | 0 | según altura |
| Facu | Aérea | 6 | 12 | 12 | 75 | 310 | 0 | 0 | — |
| Facu | Rayo | 16 | 1 | 32 | 92 | 1360 | 22 | 63 | vuelo |
| Facu | Sobrecarga | 32 | 1 | 13 | 0 | — | 40 | 630 | 300 |
| Facu | Error 404 | 24 | 5 | 34 | 30 | 386 | 55 | 540 | 120 |
| Joaco | Manotazo | 7 | 4 | 12 | 54 | 270 | 0 | 0 | — |
| Joaco | Martillo | 13 | 5 | 21 | 106 | 346 | 0 | 0 | — |
| Joaco | Botinazo | 9 | 4 | 16 | 66 | 307 | 0 | 0 | — |
| Joaco | Demolición | 17 | 6 | 26 | 136 | 389 | 0 | 0 | — |
| Joaco | Barrida corta | 10 | 4 | 21 | 62 | 320 | 0 | 0 | caída 39 |
| Joaco | Barrida larga | 16 | 6 | 29 | 98 | 399 | 0 | 0 | caída 46 |
| Joaco | Gancho | 13 | 6 | 32 | 143 | 254 | 0 | 0 | según altura |
| Joaco | Paciencia | 4 | 20 | 26 | 0 | frontal | 35 | 300 | 20 |
| Joaco | Hombrazo automático | 6 | 5 | 22 | 120 | 396 | incluido | — | caída 44 |
| Joaco | Aérea | 8 | 12 | 14 | 87 | 322 | 0 | 0 | — |
| Joaco | Captura y patada | 22 | 1 | 31 | 160 | 1040 | 42 | 300 | 86 |
| Joaco | Trago | 44 | 1 | 16 | 0 | — | 32 | 540 | 270 |

Para proyectiles, el tick activo crea una sola instancia. El vuelo posterior es independiente. El retorno de Captura se aplica al lanzamiento fallido. Cuando conecta, prevalece la secuencia de la esfera y luego Joaco recupera la postura durante 12 ticks.

## Ataques bajos y contraataque

La dirección abajo se registra con la pulsación. Las dos patadas agachado golpean a la altura del tobillo y derriban. La guardia de pie deja los pies expuestos. Para cubrirse hace falta abajo y guardia. El gancho arranca agachado y su zona activa sube 135 unidades en seis ticks. Al impactar da un impulso vertical que depende de la altura del rival para mantenerlo en pantalla. Se puede bloquear de pie o agachado. Una patada aérea que conecta antes de que el gancho esté activo interrumpe la preparación.

Paciencia es la tercera habilidad de Joaco. El costo se paga al activarla. Durante los ticks 4 a 23, si recibe un puño, patada de pie, gancho o ataque aéreo frontal, Joaco desvía el ataque y sale del estado defensivo. Tras 7 ticks de pausa, carga un hombrazo con caja propia. Tiene seis ticks de preparación y no vuelve a cobrar energía. El contrincante puede esperar el final de la postura para atacar o usar una barrida, el rayo o Error 404. La CPU usa los mismos comandos y recursos.

## Reglas

- Cada ronda inicia con 60 de energía. Tope de 100, regeneración de 0,065 por tick. Conectar un básico devuelve 8. Bloquear suma 5 y recibir un golpe devuelve el 8,5 % del daño. Costos y recargas se aplican al iniciar, incluso si se interrumpe la preparación.
- Se guarda la última pulsación durante 8 pasos activos. Desde el primer tick posterior al contacto hasta 6 después de la fase activa se puede cancelar Directo/Manotazo hacia patada ligera, puño fuerte o rayo cuando esté disponible. Patada ligera enlaza con puño fuerte o patada fuerte. Puño fuerte enlaza con patada fuerte o rayo. Las rutas no regresan al inicio.
- Cada golpe consecutivo pierde 12 puntos porcentuales de daño hasta un piso de 55 %. El impacto detiene a ambos 5 ticks, u 8 si el daño base es al menos 85. La guardia frontal correcta detiene 4 ticks y restringe acciones otros 9 o 14. No hay daño residual al bloquear. Saltar permite cruzar y esquivar proyectiles. Hay un solo ataque por salto.
- El rayo avanza 30 unidades por paso y la esfera 23. Ambos descienden desde la mano. Sobrecarga dura 5 segundos, multiplica el daño propio por 1,25 y el recibido por 0,82. El trago dura 4,5 segundos y multiplica el recibido por 0,60. Se puede interrumpir a ambos antes de la activación. No se acumulan.
- Error 404 mantiene el estado 120 ticks sin intervención. El primer golpe lo reemplaza por la reacción normal. La inmunidad a otro 404 dura 360 ticks desde el contacto. La recarga es de 540.
- Captura reduce la figura, la lleva hacia Joaco, prepara la patada y la impulsa desde el tick 55. La esfera se abre en los últimos 8 ticks. En el 86 se libera al rival y se aplica daño una sola vez. Si golpean a Joaco durante la captura, la secuencia se cancela. La escala se calcula al dibujar y no modifica la entidad. Al salir se separan los cuerpos dentro de los límites.
- Gana quien obtiene dos rondas. Al agotarse los 99 segundos se compara la proporción de vida restante. El empate consume ronda sin punto. La revancha crea una partida nueva.

## Experimentos de la primera versión

| Prueba | Inicial | Resultado elegido | Motivo |
|---|---|---|---|
| Rayo y salto | Altura 355, velocidad 36, impulsos 29 y 27,8 | Altura 278 tras salir de la mano, velocidad 30, impulsos 30,5 y 29,8 | El primer salto de Joaco chocaba en ambas orientaciones. Ahora pasa a distancia 790 si despega tras 16 pasos. Se limitó el último avance a la distancia residual. |
| Error 404 frente a guardia y pulsos de puño cada 18 ticks | Conservar aturdimiento tras el impacto daba 129 de daño total o 160 con Sobrecarga | Cortarlo con el primer golpe da 68 o 85 | Se recupera la posibilidad de bloquear los siguientes ataques. Conserva los 120 ticks si nadie interviene. |
| Cadena de cuatro básicos de Facu a distancia 210 | Sin potenciar, 232 | Con Sobrecarga, 291 | La diferencia incluye el redondeo de cada golpe. |
| Vida de Joaco | 1080, Facu ganó 203/360 | 1110, Facu ganó 185/360 | Misma lista de semillas y tres dificultades. Es una señal para pruebas humanas, no una medida definitiva de equilibrio. |

En la versión 3 se compararon 360 partidas con las mismas semillas por variante. [Hombrazo de 147](pruebas/v3-147.txt) dio 195 victorias a Joaco. [Hombrazo de 120](pruebas/v3-120.txt) dio 186. Quedó en 120 para acercar los resultados sin cambiar la ventana de reacción.

Los tiempos y costos no indicados como cambios conservan su primer valor. Los valores se probaron en simulación. El ritmo percibido y el margen para reaccionar con un mando necesitan partidas humanas.