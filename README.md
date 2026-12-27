# 🐧 PengVIn para Steam Machine | MuchoGráfico

<img width="1344" height="756" alt="MG" src="https://github.com/user-attachments/assets/c59ae352-46e5-41bc-9452-9f6b0aa07bc9" />

Instaladores experimentales para facilitar la configuración de PengVIn en Steam Machine, incluyendo soporte para FSR 4, el modelo INT8 y ajustes adicionales del sistema.

Este proyecto nace como una iniciativa de MuchoGráfico para ayudar a la comunidad de Steam Machine a experimentar con diferentes configuraciones gráficas y posibles mejoras de rendimiento.

🌐 Web oficial: https://www.muchografico.net | https://www.youtube.com/@MuchoGraficoSM

## ⚠️ Aviso importante

**Estos instaladores son experimentales y solo han sido probados en una máquina Steam Machine.**

Su funcionamiento no está garantizado y podrían producir errores o modificaciones no deseadas en el sistema.

Antes de utilizarlos:

- Realiza una copia de seguridad de tus partidas y configuraciones.
- Comprueba que dispones de suficiente espacio libre.
- Revisa el contenido de los scripts.
- Utilízalos bajo tu propia responsabilidad.

PengVIn es un proyecto independiente y no oficial.

Este repositorio no está afiliado a Rockstar Games, Take-Two Interactive ni Valve.

**No se incluyen archivos de GTA VI, copias del videojuego, ROM, claves ni contenido protegido por derechos de autor.**

## 📦 Instaladores disponibles

### 1. instalar-parche-pengvin.sh

**Para usuarios que ya tienen PengVIn instalado.**

Este script está diseñado para:

- Activar LAVD, un planificador del procesador.
- Descargar PengVIn.
- Aplicar un parche experimental para reconocer la GPU de Steam Machine.
- Compilar e instalar la versión modificada.

### 2. pengvin-todo-en-uno.sh

**Para usuarios que empiezan desde cero.**

Este script está diseñado para:

- Instalar Radicle y PengVIn si no están presentes.
- Activar LAVD.
- Descargar y aplicar el parche de compatibilidad.
- Compilar e instalar PengVIn.

**Utiliza únicamente uno de los dos instaladores.**

## ▶️ Instrucciones de instalación

### Paso 1. Cambiar al escritorio

En Steam Machine:

Steam > Energía > Cambiar a escritorio.

### Paso 2. Descargar el instalador

Descarga uno de los archivos `.sh` disponibles en este repositorio.

### Paso 3. Abrir Konsole

Abre la aplicación Konsole desde el escritorio.

### Paso 4. Ejecutar el script

Escribe:

`bash `

Después del espacio, arrastra el archivo descargado a la ventana de Konsole y pulsa Intro.

**No ejecutes scripts descargados de Internet sin revisar previamente su contenido.**

### Paso 5. Configurar PengVIn

Cuando termine el proceso, abre PengVIn y selecciona:

- FSR 4
- Modelo INT8

Estas opciones dependerán de la compatibilidad de la versión instalada.

⚠️ Si PengVIn no aparece en el menú o sale GLIBC_2.44 not found, es porque
se compiló dentro de un contenedor (Distrobox) y hay que abrirlo desde él.

    Pulsa el botón Steam > Energía > Cambiar a escritorio.
    Descarga "abrir-pengvin.sh".
    Abre Konsole.
    Escribe "bash", un espacio, arrastra el archivo a la ventana y pulsa Intro.
    Se creará el acceso directo "PengVIn (parche)" en el escritorio.

Abrirlo desde el modo juego

En el escritorio, abre Steam > Juegos > Añadir un juego que no es de Steam a mi biblioteca > marca "PengVIn (parche)" y añádelo.

## 💾 Requisitos y consideraciones

- Steam Machine.
- Aproximadamente 30 GB de espacio libre.
- Conexión a Internet.
- Tiempo suficiente para descargar y compilar los componentes.

El parche todavía no está aprobado oficialmente.

**No se garantiza un aumento de FPS ni una mejora de estabilidad.**

## 🔄 Cómo revertir los cambios

### Desactivar LAVD

Si tu versión de SteamOS admite el comando, puedes utilizar:

`steamosctl set-cpu-scheduler none`

### Eliminar el parche

Actualiza o reinstala PengVIn utilizando su procedimiento oficial.

Estas acciones no garantizan revertir cualquier otro cambio realizado por los scripts.

## 🐛 Comunicar errores

Si encuentras algún problema, abre una incidencia en la pestaña Issues del repositorio.

Indica:

1. Qué instalador has utilizado.
2. En qué paso se produce el error.
3. Qué mensaje aparece en Konsole.
4. Qué versión del sistema utilizas.
5. Si PengVIn ya estaba instalado.

No compartas contraseñas, tokens ni información personal en los registros de errores.

## 🎮 Resultados de rendimiento

Nos interesa conocer los resultados obtenidos por la comunidad.

Si pruebas los instaladores, comparte:

- Juego probado.
- Resolución utilizada.
- Ajustes gráficos.
- FPS antes de aplicar las modificaciones.
- FPS después de aplicarlas.
- Problemas de estabilidad encontrados.

## 📢 Aviso legal

Este proyecto tiene una finalidad informativa, técnica y experimental.

Los instaladores no contienen videojuegos comerciales ni proporcionan acceso a copias no autorizadas.

Los nombres y marcas de terceros pertenecen a sus respectivos propietarios.

MuchoGráfico no garantiza la compatibilidad, seguridad o funcionamiento de los scripts.

## ❤️ MuchoGráfico

Proyecto creado para la comunidad de Steam Machine.

🌐 https://www.muchografico.net

Gracias por participar y compartir vuestros resultados.
