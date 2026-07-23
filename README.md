# Equipos y Jugadores

Aplicación móvil desarrollada en Flutter para gestionar equipos de fútbol y sus
jugadores. La información se guarda en una base de datos **SQLite**, administrada
por una API que la aplicación consume para mostrar y modificar los datos.

## Descripción

La aplicación permite llevar el registro de varios equipos y de los jugadores que
forman parte de cada uno. Cada equipo se presenta con una imagen a modo de banner
y cada jugador con su fotografía, de manera que la información resulte más visual.

_Captura sugerida: pantalla principal con la lista de equipos y sus banners._

![Lista de equipos](capturas/lista-equipos.png)

## Entidades

En la aplicación participan dos entidades relacionadas entre sí:

- **Equipos.** Representan a cada club. Además de su información general, cada
  equipo cuenta con una imagen que se muestra como banner.
- **Jugadores.** Cada jugador pertenece a un equipo e incluye su fotografía. Un
  mismo equipo puede reunir a varios jugadores.

La relación es sencilla: un equipo agrupa a varios jugadores, y al eliminar un
equipo se eliminan también todos sus jugadores.

_Captura sugerida: detalle de un equipo con su banner y la lista de sus jugadores._

![Detalle de un equipo](capturas/detalle-equipo.png)

## Operaciones

La aplicación cubre las cuatro operaciones básicas (crear, consultar, editar y
eliminar), tanto para los equipos como para los jugadores:

- **Consultar.** Al abrir la aplicación se muestra la lista de equipos, y al
  seleccionar uno se accede a su detalle junto con sus jugadores.
- **Crear.** Se pueden añadir nuevos equipos y, dentro de cada equipo, nuevos
  jugadores.
- **Editar.** Los equipos y los jugadores se pueden modificar en cualquier momento.
- **Eliminar.** Se pueden borrar equipos y jugadores; al borrar un equipo se
  eliminan también sus jugadores.

_Captura sugerida: formulario para crear o editar un equipo, con la vista previa de la imagen._

![Formulario de equipo](capturas/formulario-equipo.png)

_Captura sugerida: formulario para crear o editar un jugador._

![Formulario de jugador](capturas/formulario-jugador.png)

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
