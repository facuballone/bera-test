# Combate y balance de la versión 5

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
| Facu | Puño electromagnético | 16 | 5 | 28 | 116 | 535 | 25 | 150 | caída 44 |
| Facu | Glitch Dash | 19 | 4 | 23 | 64 | 258 | 32 | 300 | cruce de 7 a 14 |
| Facu | Overclock | 28 | 1 | 12 | 0 | — | 40 | 630 | 300 |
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
| Ari | Gancho corto | 5 | 3 | 11 | 43 | 227 | 0 | 0 | — |
| Ari | Volado | 11 | 4 | 19 | 86 | 280 | 0 | 0 | — |
| Ari | Rodillazo | 8 | 4 | 15 | 56 | 193 | 0 | 0 | — |
| Ari | Borcegazo | 15 | 5 | 24 | 103 | 334 | 0 | 0 | — |
| Ari | Patada voladora | 8 | 13 | 14 | 85 | 325 | 0 | 0 | — |
| Ari | Tobillazo | 9 | 4 | 19 | 51 | 277 | 0 | 0 | caída 37 |
| Ari | Barrida de pogo | 15 | 5 | 26 | 82 | 353 | 0 | 0 | caída 44 |
| Ari | Gancho de abajo | 11 | 6 | 30 | 115 | 225 | 0 | 0 | según altura |
| Ari | Riff infernal | 20 | 1 | 16 | 74 | 1150 | 25 | 180 | onda a 24 por paso |
| Ari | Headbanging | 12 | 3 | 29 | 144 | 194 | 36 | 300 | agarre de 38 |
| Ari | Salamazo | 20 | 6 | 32 | 148 | 466 | 45 | 390 | lanzamiento |

Para proyectiles, el tick activo crea una sola instancia. El vuelo posterior es independiente. El retorno de Captura se aplica al lanzamiento fallido. Cuando conecta, prevalece la secuencia de la esfera y luego Joaco recupera la postura durante 12 ticks.

## Presión y especiales de Ari

Ari tiene 1020 de vida. Al avanzar acelera de 9,6 a 13,6 unidades por paso entre los pasos 3 y 9. Sus zancadas durante el ataque se frenan antes de cruzar al rival. Los alcances de la tabla se miden desde el ancla móvil. El rodillazo avanza hasta 99 unidades y el volado hasta 82.

- **Riff infernal** proyecta una onda a 265 de altura. El rival puede saltarla o cubrirse de pie o agachado.
- **Headbanging** agarra al rival de pie incluso en guardia. Agacharse o saltar evita el agarre. Si conecta, los impactos llegan en los pasos 9, 23 y 38. Hacen 36, 36 y 72 de daño base, con una sola escala de combo para la secuencia y ajuste por Trago en cada contacto. El tercero derriba. Los 29 pasos de recuperación de la tabla corresponden al fallo.
- **Salamazo** lanza al rival por el aire con un golpe de salame gigante. Se puede bloquear. La preparación y la recuperación lo hacen arriesgado si se tira al aire.
- El gancho corto enlaza con rodillazo o volado. El rodillazo permite volado, Headbanging o borcegazo. El volado admite Salamazo o Riff. Se probaron **F → V → E** y **F → V → G → R** en ambos sentidos.

[Balance de la versión 5](pruebas/v5-salto.txt). En tres niveles y alternando lados, la CPU de Ari ganó 174 de 360 peleas contra Facu y 202 de 360 contra Joaco. Las cifras sirven para comparar configuraciones de CPU. Falta evaluar el equilibrio en partidas humanas.

## Especiales de Facu

- **Puño electromagnético**. El guante golpea una vez y lanza al rival con empuje horizontal inicial de 62. Tiene una caja cuerpo a cuerpo de 535 de alcance. Las 102 unidades de semiancho de Joaco permiten conectar a menos de 637 de distancia entre anclas.
- **Glitch Dash**. El paso 7 fija el destino según la posición del rival. A 840 unidades o menos, Facu apunta a 242 unidades detrás de Joaco. Si no caben las 208 mínimas entre ambos y la pared, queda enfrente. Desde más lejos avanza 600. Entre los pasos 7 y 14 no choca ni recibe golpes. Reaparece en el 15, mira al rival y puede recibir daño. El codazo sale en el 19. La guardia sostenida gira con el cruce. Un salto anticipado puede evitar tanto el codazo como el guante.
- **Overclock**. A partir del paso 28, durante 300 pasos activos, cada ataque de Facu que hace daño confirma una réplica. Se guarda la pose del primer impacto. Cinco pasos activos después, la réplica inflige el 30 % del daño ya ajustado por combo y Trago, redondeado al entero más cercano. Hay 3 cuadros de pausa. Cuenta para los impactos y el daño del marcador. Conserva la trayectoria, el tiempo de reacción y la escala de los golpes originales. No devuelve energía a Facu. Un bloqueo, una contra o un fallo no generan réplica. La ya confirmada se resuelve aunque venza el reloj de Overclock. El fin de ronda y el reinicio la eliminan.
- **Ejemplo probado en los dos sentidos**. Con energía al máximo y 700 unidades de distancia, activar Overclock y encadenar Glitch Dash → Directo → Frontal → Cruzado → Puño electromagnético contra Joaco quieto suma 10 impactos y 344 de daño. F → V → G → B sin poderes hace 232 de daño, y con Overclock hace 302.

## Ataques bajos y contraataque

La dirección abajo se registra con la pulsación. Las dos patadas agachado golpean a la altura del tobillo y derriban. La guardia de pie deja los pies expuestos. Para cubrirse hace falta abajo y guardia. El gancho arranca agachado y su zona activa sube 135 unidades en seis ticks. Al impactar da un impulso vertical que depende de la altura del rival para mantenerlo en pantalla. Se puede bloquear de pie o agachado. Una patada aérea que conecta antes de que el gancho esté activo interrumpe la preparación.

Paciencia es la tercera habilidad de Joaco. El costo se paga al activarla. Durante los ticks 4 a 23, si recibe un puño, patada de pie, gancho o ataque aéreo frontal, Joaco desvía el ataque y sale del estado defensivo. Tras 7 ticks de pausa, carga un hombrazo con caja propia. Tiene seis ticks de preparación y no vuelve a cobrar energía. El contrincante puede esperar el final de la postura para atacar o usar una barrida, Puño electromagnético o Glitch Dash. La CPU usa los mismos comandos y recursos.

## Reglas

- Cada ronda inicia con 60 de energía. Tope de 100, regeneración de 0,065 por tick. Conectar un básico devuelve 8. Bloquear suma 5 y recibir un golpe devuelve el 8,5 % del daño. Costos y recargas se aplican al iniciar, incluso si se interrumpe la preparación.
- Se guarda la última pulsación durante 8 pasos activos. Desde el primer tick posterior al contacto hasta 6 después de la fase activa se puede cancelar Directo/Manotazo hacia patada ligera, puño fuerte o Puño electromagnético cuando esté disponible. Patada ligera enlaza con puño fuerte o patada fuerte. Puño fuerte enlaza con patada fuerte o Puño electromagnético. Tras un codazo que hace daño se puede encadenar Directo. Las rutas no regresan al inicio.
- Cada golpe consecutivo pierde 12 puntos porcentuales de daño hasta un piso de 55 %. El impacto detiene a ambos 5 ticks, u 8 si el daño base es al menos 85. La guardia frontal correcta detiene 4 ticks y restringe acciones otros 9 o 14. No hay daño residual al bloquear. Saltar permite cruzar y esquivar proyectiles. Hay un solo ataque por salto.
- La esfera avanza 23 unidades por paso y desciende desde la mano. El trago dura 4,5 segundos y multiplica el daño recibido por 0,60. Tanto Trago como Overclock pueden interrumpirse antes de la activación y no se acumulan.
- Captura reduce la figura, la lleva hacia Joaco, prepara la patada y la impulsa desde el tick 55. La esfera se abre en los últimos 8 ticks. En el 86 se libera al rival y se aplica daño una sola vez. Si golpean a Joaco durante la captura, la secuencia se cancela. La escala se calcula al dibujar y no modifica la entidad. Al salir se separan los cuerpos dentro de los límites.
- Gana quien obtiene dos rondas. Al agotarse los 99 segundos se compara la proporción de vida restante. El empate consume ronda sin punto. La revancha crea una partida nueva.

## Pruebas de la versión 4

En las mismas 360 partidas simuladas, Facu ganó [195 con recarga del cruce de 255 pasos](pruebas/v4-116.txt), [182 al llevarla a 300](pruebas/v4-dash300.txt) y [177 al ajustar también las cajas del puño y el codazo para permitir esquivarlos al saltar](pruebas/v4-final.txt). Las victorias por nivel fueron 52, 64 y 61 sobre 120. Estos datos describen a la CPU. El ritmo y la dificultad de la defensa necesitan partidas humanas.

## Experimentos de la primera versión

| Prueba | Inicial | Resultado elegido | Motivo |
|---|---|---|---|
| Rayo y salto | Altura 355, velocidad 36, impulsos 29 y 27,8 | Altura 278 tras salir de la mano, velocidad 30, impulsos 30,5 y 29,8 | El primer salto de Joaco chocaba en ambas orientaciones. Ahora pasa a distancia 790 si despega tras 16 pasos. Se limitó el último avance a la distancia residual. |
| Error 404 frente a guardia y pulsos de puño cada 18 ticks | Conservar aturdimiento tras el impacto daba 129 de daño total o 160 con Sobrecarga | Cortarlo con el primer golpe da 68 o 85 | Se recupera la posibilidad de bloquear los siguientes ataques. Conserva los 120 ticks si nadie interviene. |
| Cadena de cuatro básicos de Facu a distancia 210 | Sin potenciar, 232 | Con Sobrecarga, 291 | La diferencia incluye el redondeo de cada golpe. |
| Vida de Joaco | 1080, Facu ganó 203/360 | 1110, Facu ganó 185/360 | Misma lista de semillas y tres dificultades. Es una señal para pruebas humanas, no una medida definitiva de equilibrio. |

En la versión 3 se compararon 360 partidas con las mismas semillas por variante. [Hombrazo de 147](pruebas/v3-147.txt) dio 195 victorias a Joaco. [Hombrazo de 120](pruebas/v3-120.txt) dio 186. Quedó en 120 para acercar los resultados sin cambiar la ventana de reacción.

Las pruebas de Rayo, Sobrecarga y Error 404 corresponden a versiones anteriores. La versión 4 los reemplaza por los especiales actuales.
