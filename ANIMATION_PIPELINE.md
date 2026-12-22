# Producción de animaciones

## Flujo utilizado

1. Comparar la cara y el cuerpo completo del póster aprobado. Conservarlo fuera de game. Pedir hojas transparentes de tres columnas por dos filas, seis poses completas mirando a la derecha. Reusar el póster como referencia de identidad y la hoja base para intermedios. Mantener manos, botas y accesorios dentro del dibujo. No imprimir nombres ni dibujar la sombra.
2. Revisar a ojo y medir alfa. En la hoja de reacciones de Joaco el fondo semitransparente tenía alfa mínimo de 105. El importador normaliza esa hoja por separado. No modificar el original.
3. Ejecutar desde la raíz con Node 22 y npm:

```powershell
npm.cmd ci --prefix tools
node tools/atlas.cjs
```

La utilidad usa Sharp para decodificar y empaquetar. Busca componentes conectados, verifica seis islas principales por hoja, ordena filas, registra límites y conserva un borde de alfa. Si cambia un original, revisar el orden, huecos y accesorios pequeños. Vuelve a guardar los sprites y retratos en game/art. Las dependencias no se distribuyen con el juego.

4. Ajustar en [poses.gd](game/ui/poses.gd) el factor de altura H y el ancla horizontal ANCHOR de cada recorte. La posición del suelo es común y el pie de apoyo guía el ancla en patadas. Las figuras tienen un único sentido de dibujo. El reflejo lateral también invierte el lado del reloj y la botella.
5. F7 inspecciona dibujos, no una cronología de ataque. Usar F2, F3 y F4 durante una partida local para revisar las transiciones reales, el alcance y la recuperación. [photos.gd](game/tests/photos.gd) captura el juego con entradas reproducibles. Los destellos, guante, interferencia, vibración y la esfera se dibujan por separado.

| Hoja | Índices internos | Contenido |
|---|---|---|
| base | 0–5 | Guardias, pasos, cobertura, postura baja |
| attack | 6–11 | Anticipación, puños y patadas |
| hurt | 12–17 | Salto, patada aérea, impacto, suelo, levantada |
| power | 18–23 | Gestos especiales distintos para cada luchador |
| motion | 24–29 | Cambios de peso, pasos y aterrizaje |
| transition | 30–35 | Intermedios de ataque, retorno y victoria |
| fall | 36–41 | Despegue, ápice, descenso, caída y recuperación |
| low | 42–47 | Apoyo en una mano, dos extensiones de pierna, carga del gancho, subida y remate |
| tech | 48–53 | Solo Facu. Carga, puño y retorno, impulso de Glitch Dash, codazo y recuperación |
| patience | 48–53 | Solo Joaco. Mirada baja, cobertura, enojo, carga, hombrazo y retorno |

La opción `node tools/atlas.cjs --tech` regenera únicamente los seis recortes nuevos desde [tech.png](characters/Facu/tech.png). Las anclas usan los apoyos de las botas. El codazo extendido llega aproximadamente a 252 unidades del ancla. Los puntos de los antebrazos en [tech.gd](game/ui/tech.gd) alinean los circuitos con los gestos. El visor muestra la ilustración y la pelea agrega los efectos. Ver [instrucción de generación y referencias](characters/Facu/tech.md).

## Ari

Para reconstruir solo sus 43 dibujos y su retrato, ejecutá `node tools/atlas.cjs --ari`. El orden de [las hojas de Ari](characters/Ari/README.md) difiere del de Facu y Joaco. Los índices 0–5 son de base, 6–11 de golpes, 12–17 de movimientos y victoria, 18–23 de reacciones y 24–29 de ataques bajos y gancho. Los índices 30–32 corresponden a la guitarra, 33–35 al agarre y 36–41 al salame. El 42 usa la guardia de referencia. El retrato sale de su póster.

La función `ari_index` de poses.gd elige cada gesto. [ari_fx.gd](game/ui/ari_fx.gd) agrega los trazos y la onda en tiempo de juego. [ari_photos.gd](game/tests/ari_photos.gd) reproduce las capturas 55 a 70 con el simulador.

## Comparación de alternativas

Estas son decisiones de producción. Solo las hojas de poses, el procesamiento local y la reproducción con código se probaron en esta entrega. No se midieron costos ni rendimiento de los otros métodos.

| Método | Calidad, coherencia y uso | Costo y escala |
|---|---|---|
| Hojas generadas con referencia | Un lote comparte diseño y facilita la revisión. Puede mezclar filas, deformar accesorios y producir fondos con alfa residual. | Producción integrada, revisión por lote y texturas simples en ejecución. Elegida. |
| Poses individuales condicionadas | Útiles para rehacer una silueta difícil. Mayor riesgo de deriva al cambiar de encuadre. | Más iteraciones y ajuste manual. Conviene reservarlas para correcciones. |
| Dibujo tradicional | Excelente control de caras, arcos y contactos. [Krita](https://docs.krita.org/en/user_manual/animation.html) es una opción para limpiar intermedios. | Exige trabajo de dibujo por cuadro. El resultado se reproduce con el mismo sistema. |
| Esqueleto 2D | Reutiliza ciclos con buena continuidad. Los giros de torso y la ropa abierta exigen piezas adicionales. | Inversión por personaje, pocos archivos por acción. Ver [esqueletos de Godot](https://docs.godotengine.org/en/stable/tutorials/animation/2d_skeletons.html). |
| Mallas | Útiles para telas secundarias. Estirar una cara o el estampado compromete el dibujo. | Requiere pesos y revisión por pose. |
| Cinemática inversa | Fija manos o pies a objetivos. Puede resolver mal rodillas o codos sin restricciones. | Adecuada para estudiar poses y mantener el apoyo. Requiere rig. |
| Interpolación | Rellena trayectorias lentas. Puede duplicar dedos o emborronar un golpe que necesita un corte preciso. | Barata en reproducción si se hornea. Aumenta memoria y revisión. |
| Código y animación procedimental | Temporización exacta, arcos, proyectiles, chispas y cámara adaptables. El dibujo sigue dando la anatomía. | Muy reutilizable. Medir el costo de transparencias. Elegida para lógica y efectos. |
| Vídeo y extracción de cuadros | Permite estudiar aceleración. El fondo, las manos y las caras pueden cambiar durante el movimiento. | Mucha limpieza, recorte y descarte. No se contrató ningún servicio. |
| Referencia 3D auxiliar | Permite planear giros y comprobar volumen antes de dibujar. | Modelado y rig iniciales altos. Aprovechable para acciones complejas, sin render 3D visible. |
| Híbrido aplicado | Figuras completas, anclas manuales, estados a 60 Hz y efectos independientes. | Abarata variantes de tiempos y efectos. Requiere más arte para cada acción nueva. |

Como antecedentes para consistencia se revisaron [IP-Adapter](https://arxiv.org/abs/2308.06721) y [Animate Anyone](https://arxiv.org/abs/2311.17117). No se instalaron esos modelos. El mayor margen de mejora está en agregar dibujos específicos entre la preparación y la extensión, revisar la posición del pie de apoyo y mantener idénticos los detalles pequeños en ambos sentidos.
