# 🐧 PengVIn App para Steam Machine | MuchoGráfico

<img width="1344" height="756" alt="MuchoGráfico" src="https://github.com/user-attachments/assets/c59ae352-46e5-41bc-9452-9f6b0aa07bc9" />


🎮 Instala, actualiza y desinstala PengVIn con botones, sin escribir comandos.

PengVIn App es una herramienta experimental creada por MuchoGráfico para facilitar la instalación, actualización y desinstalación de PengVIn en Steam Machine.

El proyecto incorpora un ajuste específico para reconocer la GPU de Steam Machine, permite utilizar las optimizaciones compatibles con FSR 4 INT8 y automatiza diferentes tareas de configuración del sistema.

Nuestra intención es facilitar el acceso a estas herramientas, especialmente a quienes no tienen experiencia utilizando Linux.

🌐 Web oficial: https://www.muchografico.net 

▶️ YouTube: https://www.youtube.com/@MuchoGraficoSM

Así corre PengVIn en Steam Machine con nuestra app: [![Grand Theft Auto VI en Steam Machine | FSR 4 y PengVIn | Rendimiento y Mejores Ajustes](https://youtube.com)](https://www.youtube.com/watch?v=dfEgmB7rCbA)
 (el vídeo no corre la última versión de PengVIn, en breve subiremos nuevo gameplay mostrando nuevas zonas y mejor rendimiento/mejores visuales)

---

## 🚀 Última versión: v0.3.0-beta

Esta actualización supone un cambio importante respecto a las versiones anteriores.

Ahora disponemos de una aplicación que permite gestionar PengVIn mediante botones, sin necesidad de introducir manualmente comandos en Konsole.

### ✨ Principales novedades

- ✅ Nueva aplicación "PengVIn-App.sh".
- ✅ Instalación automatizada de Radicle y PengVIn.
- ✅ Actualización de PengVIn desde la propia aplicación.
- ✅ Desinstalación de PengVIn.
- ✅ Aplicación del ajuste para la GPU de Steam Machine.
- ✅ Activación de LAVD.
- ✅ Creación de un acceso directo en el escritorio.
- ✅ Posibilidad de añadir PengVIn a Steam.
- ✅ Eliminación de copias antiguas durante las actualizaciones.
- ✅ Comprobación de compatibilidad del ajuste antes de actualizar.

PengVIn App es ahora el método recomendado para instalar y mantener PengVIn actualizado.

---

## ⚠️ Aviso importante

Este proyecto sigue siendo experimental.

La instalación principal se ha probado en nuestra Steam Machine, pero no podemos garantizar el funcionamiento de todas las funciones y configuraciones.

Antes de utilizar la aplicación:

- Realiza una copia de seguridad de tus partidas.
- Guarda tus configuraciones importantes.
- Comprueba que dispones de suficiente espacio libre.
- Revisa el contenido del archivo antes de ejecutarlo.
- Utiliza la herramienta bajo tu responsabilidad.

PengVIn es un proyecto independiente y no oficial.

Este repositorio no está afiliado a Rockstar Games, Take-Two Interactive ni Valve.

No se incluyen archivos de GTA VI, copias del videojuego, ROM, claves de activación ni contenido protegido por derechos de autor.

Cada usuario debe utilizar su propia copia legítima del juego.

---

## 🔧 Ajuste para la GPU de Steam Machine

PengVIn activa determinadas optimizaciones gráficas cuando reconoce una GPU compatible.

Nuestra aplicación incorpora el identificador "1002:7481". Este identificador se añade a la lista de GPU RDNA 3 reconocidas por PengVIn.

El objetivo es permitir la activación de optimizaciones relacionadas con:

- FSR 4 INT8.
- Agrupación de sombras.
- Agrupación de geometría.
- Otras optimizaciones compatibles.

El ajuste está basado en una modificación propuesta por la comunidad.

Recomendamos comparar el rendimiento antes y después utilizando exactamente la misma zona del juego y los mismos ajustes gráficos.

---

## 📦 PengVIn App: funciones disponibles

### 📦 Instalar

La aplicación permite:

- Instalar Radicle si todavía no está presente.
- Instalar PengVIn.
- Aplicar el ajuste específico para Steam Machine.
- Activar LAVD.
- Crear un acceso directo en el escritorio.
- Ofrecer la posibilidad de añadir PengVIn a Steam.

### 🔄 Actualizar

Permite:

- Descargar la última versión disponible de PengVIn.
- Volver a aplicar el ajuste para la GPU.
- Eliminar copias antiguas.
- Mantener el acceso directo.
- Activar LAVD.

Si una versión nueva no admite el ajuste, la aplicación solicitará confirmación antes de continuar con la instalación sin aplicarlo.

Recomendamos actualizar siempre desde PengVIn App para evitar perder el ajuste de compatibilidad.

### 🗑️ Desinstalar

Permite:

- Enviar PengVIn y sus datos a la papelera.
- Recuperar los archivos mientras no se vacíe la papelera.

La desinstalación no elimina el videojuego, Radicle ni Distrobox.

Si añadiste PengVIn a Steam, tendrás que eliminar manualmente su acceso desde la biblioteca.

---

## 🧹 PengVIn Limpieza Total

Además de PengVIn App, MuchoGráfico pone a disposición de la comunidad una nueva herramienta independiente: "PengVIn-Limpieza-Total.sh"

Esta aplicación está diseñada para eliminar los archivos residuales de PengVIn que puedan permanecer en SteamOS después de una desinstalación.

Su objetivo es facilitar una limpieza profunda del sistema y permitir que los usuarios puedan comenzar una nueva instalación sin configuraciones anteriores que puedan provocar conflictos.

### ✨ Funciones principales

- 🗑️ Eliminar archivos residuales de PengVIn.
- 🧹 Limpiar configuraciones y datos asociados.
- 📂 Eliminar carpetas utilizadas por instalaciones anteriores.
- 🔄 Preparar el sistema para una instalación limpia.
- 💾 Ayudar a recuperar espacio ocupado por archivos antiguos.

### 🚀 Cómo utilizar PengVIn Limpieza Total

1. En Steam Machine, selecciona "Steam > Energía > Cambiar a escritorio".
2. Descarga "PengVIn-Limpieza-Total.sh" desde la última Release.
3. Haz clic derecho sobre el archivo descargado.
4. Selecciona "Propiedades > Permisos".
5. Marca la opción "Es ejecutable".
6. Haz doble clic y selecciona "Ejecutar".
7. Sigue las instrucciones que aparezcan en pantalla.

### ⚠️ Precauciones

PengVIn Limpieza Total está diseñada para eliminar archivos y configuraciones de manera más profunda que la desinstalación convencional.

Antes de ejecutarla:

- Realiza una copia de seguridad de tus partidas.
- Guarda las configuraciones importantes.
- Comprueba qué carpetas y archivos se van a eliminar.
- Revisa el contenido del script.
- No interrumpas el proceso mientras esté realizando operaciones.

Algunos archivos eliminados podrían no recuperarse.

Esta herramienta sigue siendo experimental y debe utilizarse bajo la responsabilidad de cada usuario.

---

## 💾 Requisitos

Antes de comenzar, recomendamos disponer de:

- Steam Machine.
- Conexión a Internet estable.
- Aproximadamente 30 GB de espacio libre.
- Una copia legítima del videojuego.
- Copia de seguridad de partidas y configuraciones.

El proceso de descarga y compilación puede necesitar bastante tiempo.

---

## 🚀 Cómo instalar PengVIn App

### Paso 1. Cambiar al escritorio

En Steam Machine:

"Steam > Energía > Cambiar a escritorio"

### Paso 2. Descargar la aplicación

Descarga el archivo "PengVIn-App.sh" desde la última versión publicada en GitHub Releases.

### Paso 3. Dar permisos de ejecución

Haz clic derecho sobre el archivo descargado. Selecciona: "Propiedades > Permisos > Es ejecutable"

Este paso solo es necesario la primera vez.

### Paso 4. Abrir PengVIn App

Haz doble clic sobre el archivo. Selecciona:

"Ejecutar"

### Paso 5. Elegir una operación

La aplicación mostrará tres opciones:

- Instalar.
- Actualizar.
- Desinstalar.

Selecciona la operación que quieras realizar.

---

## ⚙️ Durante la instalación

Se abrirá una ventana de texto mostrando el progreso de las operaciones.

⚠️ No cierres esta ventana hasta que finalice el proceso.

Si Radicle solicita crear una identidad:

1. Introduce un apodo.
2. Introduce una contraseña.
3. Completa la configuración.

La contraseña no aparecerá mientras la escribes.

Si PengVIn se abre durante la instalación, ciérralo para permitir que el proceso continúe.

---

## 🕹️ Primer arranque de PengVIn

Cuando termine la instalación:

1. Abre "PengVIn (parche)" desde el escritorio.
2. Selecciona la carpeta donde tienes instalado tu juego.
3. Activa "FSR 4".
4. Selecciona el modelo "INT8".

Las opciones disponibles dependerán de la versión instalada y de su compatibilidad.

---

## 🎮 Añadir PengVIn al modo juego

Durante la instalación o actualización, PengVIn App preguntará si deseas añadir PengVIn a Steam.

Si aceptas, intentará crear el acceso correspondiente.

También puedes añadirlo manualmente:

1. Abre Steam desde el escritorio.
2. Selecciona "Juegos".
3. Pulsa "Añadir un juego que no es de Steam".
4. Selecciona "PengVIn (parche)".
5. Añádelo a tu biblioteca.

---

## 🐧 Ejecución mediante Distrobox

PengVIn se compila dentro de un contenedor Distrobox.

Por este motivo, debe ejecutarse desde el entorno donde se encuentra instalado y no directamente desde SteamOS.

Las versiones anteriores podían mostrar errores como:

"GLIBC_2.44 not found"

PengVIn App incorpora la creación del acceso directo necesario para ejecutar PengVIn desde su contenedor.

Si utilizas los scripts antiguos, puedes necesitar el lanzador independiente "abrir-pengvin.sh".

---

## 📂 Scripts anteriores

Antes de PengVIn App, MuchoGráfico publicó tres herramientas independientes. Estos archivos permanecen disponibles para quienes prefieran utilizarlos manualmente.

### 1. instalar-parche-pengvin.sh

Para usuarios que ya tienen PengVIn instalado.

Funciones:

- Activar LAVD.
- Descargar PengVIn.
- Aplicar el parche experimental para la GPU.
- Compilar e instalar PengVIn.

### 2. pengvin-todo-en-uno.sh

Para usuarios que empiezan desde cero.

Funciones:

- Instalar Radicle y PengVIn.
- Activar LAVD.
- Aplicar el parche de compatibilidad.
- Compilar e instalar PengVIn.

### 3. abrir-pengvin.sh

Lanzador para ejecutar PengVIn desde Distrobox.

Funciones:

- Buscar el contenedor correspondiente.
- Localizar PengVIn.
- Crear un acceso directo.
- Abrir PengVIn desde el contenedor.

Estos scripts pertenecen a versiones anteriores. Para nuevas instalaciones recomendamos utilizar PengVIn App.

---

## 🔄 Cómo revertir los cambios

### Desactivar LAVD

Si tu versión de SteamOS admite el comando:

"steamosctl set-cpu-scheduler none"

### Eliminar PengVIn

Utiliza el botón "Desinstalar" de PengVIn App. Los archivos se trasladarán a la papelera. Antes de desinstalar, guarda tus partidas y configuraciones.

### Eliminar el acceso de Steam

Si añadiste PengVIn a Steam, tendrás que eliminarlo manualmente desde la biblioteca.

### Componentes que permanecen instalados

La desinstalación no elimina:

- El videojuego.
- Radicle.
- Distrobox.

Estas operaciones no garantizan revertir cualquier modificación adicional realizada por herramientas de terceros.

---

## 🐛 Comunicar errores

Si encuentras algún problema, abre una incidencia en la pestaña "Issues" del repositorio.

Indica:

1. Qué versión de PengVIn App utilizas.
2. Qué operación estabas realizando.
3. En qué paso se produce el error.
4. Qué mensaje aparece en la ventana de texto.
5. Qué versión de SteamOS tienes instalada.

Si es posible, adjunta una captura de pantalla.

No compartas contraseñas, tokens ni información personal. Si falla una descarga, prueba de nuevo más tarde o utiliza otra conexión.

---

## 🎮 Resultados de rendimiento

Nos interesa conocer los resultados obtenidos por la comunidad.

Si pruebas PengVIn App, comparte:

- Juego probado.
- Resolución utilizada.
- Ajustes gráficos.
- Tecnologías utilizadas.
- FPS antes de aplicar el ajuste.
- FPS después de aplicar el ajuste.
- Problemas de estabilidad encontrados.

El objetivo es recopilar información real para comprobar si las modificaciones aportan ventajas.

---

## 📢 Aviso legal

Este proyecto tiene una finalidad informativa, técnica y experimental. PengVIn es una herramienta independiente y no oficial. MuchoGráfico no está afiliado, patrocinado ni respaldado por Rockstar Games, Take-Two Interactive o Valve.

Este repositorio no incluye GTA VI, videojuegos comerciales, archivos protegidos, ROM, claves de activación ni enlaces a copias no autorizadas. Los usuarios deben utilizar sus propias copias legítimas. Los nombres, marcas y contenidos de terceros pertenecen a sus respectivos propietarios. 

MuchoGráfico no garantiza la compatibilidad, seguridad o funcionamiento de la aplicación en todos los equipos.

La utilización del software se realiza bajo la responsabilidad de cada usuario.

---

## ❤️ MuchoGráfico

Proyecto creado para ayudar a la comunidad de Steam Machine.

🌐 Web oficial:
https://www.muchografico.net

▶️ Canal de YouTube:
https://www.youtube.com/@MuchoGraficoSM

Gracias por participar, compartir vuestros resultados y ayudarnos a seguir mejorando este proyecto.
