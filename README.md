# Chip UdeC

Juego de reflejos para dos jugadores en la FPGA **Nexys Video**. Dos chips de una PCB retro se envían un paquete por un bus de 16 posiciones. Si el receptor pulsa a tiempo, suma un paquete y lo devuelve. Si falla, el marcador se conserva y saca el otro chip. Gana el primero en recibir **cinco paquetes**.

![Cuadro de la pantalla PCB generado por el testbench](docs/pantalla.png)

## Jugar

Conecta la pantalla a **HDMI OUT (J8)**. La salida es vídeo digital DVI sobre HDMI, a **640 × 480 y 60 Hz**.

| Botón | Función |
| --- | --- |
| BTNC | Iniciar o volver al menú después de la partida |
| BTNL | Sacar y recibir como J1 |
| BTNR | Sacar y recibir como J2 |
| BTNU | Reiniciar |

El saque arranca a **8 pasos/s**. Al devolver, la velocidad es **8, 12 o 16 pasos/s** según cuál de las tres casillas de recepción ocupe el paquete. Un fallo muestra **PAQUETE PERDIDO**.

## Descargar el proyecto listo para Vivado

[Descargar Chip UdeC para Nexys Video](descargas/Chip_UdeC_NexysVideo.zip?raw=true). Descomprime el ZIP y abre `Chip_UdeC.xpr` en Vivado. El ZIP también incluye `Chip_UdeC.bit` para programar la placa.

## Reconstruir el proyecto

Necesitas **Vivado 2025.2** con soporte para **Artix-7**. El dispositivo de la Nexys Video es `xc7a200tsbg484-1`.

1. Clona el repositorio y, desde su raíz, ejecuta el comando de abajo en la consola con Vivado en el PATH.
2. Abre el `Chip_UdeC.xpr` generado. El top es `nexys_arcade_top`.
3. Ejecuta **Generate Bitstream**. Usa **Hardware Manager → Program Device** para cargar el archivo `.bit`.

```sh
vivado -mode batch -source crear_proyecto.tcl
```

También puedes ejecutar `source crear_proyecto.tcl` en la consola Tcl de Vivado, desde la raíz del repositorio. El video usa primitivas incluidas en Vivado.

## Fuentes y simulación

- `rtl/` contiene las máquinas Mealy y Moore, el temporizador de velocidad, el marcador, el antirrebote, el render de pantalla y el transmisor TMDS.
- `constraints/NexysVideo.xdc` define el reloj, los botones y los pares diferenciales de salida.
- `sim/tb_video.sv` verifica un cuadro completo, los símbolos TMDS, las 16 posiciones, la recepción, la pérdida y la victoria. En Vivado, ejecuta **Run Behavioral Simulation** con `tb_video` como top de simulación.

El testbench pasó y Vivado generó un bitstream con las restricciones de tiempo cumplidas. La prueba en la placa y el monitor está pendiente.

Los pines se pueden cotejar con el [XDC maestro de Digilent](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc) y el [manual de la Nexys Video](https://digilent.com/reference/_media/nexys-video/nexys_video_rm.pdf).
