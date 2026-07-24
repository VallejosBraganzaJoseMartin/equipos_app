# Equipos y Jugadores

Aplicación móvil desarrollada en Flutter para gestionar equipos de fútbol y sus
jugadores. La información se guarda en una base de datos **SQLite**, administrada
por una API que la aplicación consume para mostrar y modificar los datos.

## Descripción

La aplicación permite llevar el registro de varios equipos y de los jugadores que
forman parte de cada uno. Cada equipo se presenta con una imagen a modo de banner
y cada jugador con su fotografía, de manera que la información resulte más visual.

## Entidades

En la aplicación participan dos entidades relacionadas entre sí:

- **Equipos.** Representan a cada club. Además de su información general, cada
  equipo cuenta con una imagen que se muestra como banner.
- **Jugadores.** Cada jugador pertenece a un equipo e incluye su fotografía. Un
  mismo equipo puede reunir a varios jugadores.

La relación es sencilla: un equipo agrupa a varios jugadores, y al eliminar un
equipo se eliminan también todos sus jugadores.

## Operaciones

La aplicación cubre las cuatro operaciones básicas (crear, consultar, editar y
eliminar), tanto para los equipos como para los jugadores:

- **Consultar.** Al abrir la aplicación se muestra la lista de equipos, y al
  seleccionar uno se accede a su detalle junto con sus jugadores.
<img width="1959" height="2046" alt="Read" src="https://github.com/user-attachments/assets/e225da67-7733-416a-bfb8-68ff65846413" />

- **Crear.** Se pueden añadir nuevos equipos y, dentro de cada equipo, nuevos
  jugadores.
<img width="1959" height="2046" alt="Create" src="https://github.com/user-attachments/assets/382a8a36-ea87-4594-8330-1b3c949ce040" />

- **Editar.** Los equipos y los jugadores se pueden modificar en cualquier momento.
<img width="1959" height="2046" alt="Update" src="https://github.com/user-attachments/assets/e36263fc-b10d-4719-b16e-245955a949e8" />

- **Eliminar.** Se pueden borrar equipos y jugadores; al borrar un equipo se
  eliminan también sus jugadores.
<img width="1959" height="2046" alt="Delete" src="https://github.com/user-attachments/assets/e456a249-b0cc-4051-afdc-8ccbf32b6fe9" />


_Captura sugerida: formulario para crear o editar un equipo, con la vista previa de la imagen._


## Ejecución

Para ejecutar la aplicación se necesita tener Flutter instalado. Una vez
descargado el proyecto, se instalan las dependencias y se inicia con:

```bash
flutter pub get
flutter run
```

La aplicación se conecta a una API ya desplegada en línea:

```
https://equipos-api.onrender.com
```

Esta dirección se define en `lib/config.dart`, donde puede cambiarse en caso de
que la API se ejecute en otro lugar.
