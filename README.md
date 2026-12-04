# PuntoPapel

Sistema web de papelería desarrollado con PHP, MySQL, PDO y Tailwind CSS.

## Funciones

- Inicio y cierre de sesión de empleados.
- Panel con navegación según el rol.
- CRUD de productos: creación, consulta, edición, baja lógica y reactivación.
- Creación de productos con stock inicial cero.
- Historial de las 100 ventas más recientes.
- Registro de ventas locales de un producto con la cantidad elegida.
- Consulta de diez reportes mediante procedimientos almacenados.
- Catálogo público sin inicio de sesión.
- Respaldo manual y ejecución programada en Windows.
- Restauración del respaldo en una base de prueba.

## Requisitos

- Laragon con PHP 8 o superior.
- MySQL 8.0.16 o superior; las pruebas se realizaron con MySQL 8.4.3.
- Extensión pdo_mysql habilitada.
- Base de datos puntopapel y cuentas técnicas configuradas.
- Bash y herramientas mysql y mysqldump para respaldo y restauración.
- Node.js y npm únicamente para regenerar los estilos.

El CSS compilado de Tailwind está incluido en el repositorio.
La aplicación no depende del CDN de Tailwind.

## Base de datos y configuración

Los scripts de instalación están organizados en este orden:

1. sql/01_schema.sql: tablas, restricciones e índices.
2. sql/02_seed.sql: datos iniciales.
3. sql/03_users_roles.sql: cuentas, roles y privilegios.
4. sql/04_triggers.sql: automatización y auditoría.
5. sql/05_procedures.sql: procedimientos y permisos de ejecución.

Antes de instalar:

- Revisar los scripts y utilizar una instancia de desarrollo.
- Configurar contraseñas propias para las cuentas técnicas.
- Revisar las cuentas indicadas como DEFINER.
- No ejecutar scripts de creación o poblado sobre una base con datos
  que se deban conservar sin revisar previamente su contenido.

Crear config/secrets.local.php tomando como referencia
config/secrets.example.php y configurar las credenciales locales
que utiliza conectarSegunRol().

Las cuentas técnicas de MySQL son diferentes de los usuarios
que inician sesión en la aplicación.

Las contraseñas de los usuarios web deben almacenarse como hashes.
La utilidad utilities/01_generate_password.php genera un hash,
pero no crea usuarios ni actualiza sus contraseñas automáticamente.

## Ejecución local

1. Iniciar MySQL desde Laragon.
2. Abrir una terminal de Laragon en la carpeta del proyecto:

```bat
cd /d C:\laragon\www\PuntoPapel_Parte5
```

3. Iniciar el servidor PHP:

```bat
php -S localhost:8001 -t public
```

4. Mantener esa terminal abierta.
5. Abrir http://localhost:8001 en el navegador.

Para ejecutar otros comandos, utilizar una segunda terminal.

Si el proyecto está en otra ubicación, adaptar la ruta.

La raíz pública debe ser public. Así, config, repositories,
sql y backups quedan fuera de los archivos servidos por PHP.

## Estructura

- assets/css: archivo fuente y CSS generado de Tailwind.
- config: configuración de conexiones y credenciales locales.
- includes: sesiones, permisos, helpers y diseño compartido.
- includes/forms: formularios reutilizables.
- repositories: consultas SQL y llamadas a procedimientos.
- modules: lógica y pantallas de los módulos.
- modules/auth: inicio y cierre de sesión.
- modules/portal: catálogo público.
- public: puntos de entrada accesibles desde el navegador.
- public/assets/css: copia del CSS utilizada por la aplicación.
- sql: scripts de base de datos, respaldo y restauración.
- utilities: herramientas de mantenimiento.
- backups: respaldos locales y archivo de protección .htaccess.

La aplicación utiliza una arquitectura modular: las pantallas,
el acceso a datos y las funciones compartidas se organizan
por responsabilidad.

## Seguridad

- Las consultas con datos recibidos utilizan parámetros preparados.
- Los formularios de escritura incluyen token CSRF.
- Los módulos protegidos comprueban la sesión y el rol.
- Las contraseñas web se verifican con password_verify().
- Las conexiones técnicas a MySQL se seleccionan según el rol.
- La administración de productos se limita a admin y almacenista.
- La baja de productos es lógica: conserva el registro y su historial.
- El stock no se modifica desde el formulario de edición de productos.

No publicar estos archivos ni su contenido:

- config/secrets.local.php
- config/mysql-backup.cnf
- Respaldos SQL y archivos de registro.
- Archivos con contraseñas reales.

El archivo backups/.htaccess contiene Require all denied para
bloquear el acceso mediante Apache cuando su configuración
permite aplicar estas directivas.

El servidor integrado de PHP no interpreta .htaccess; por eso
se inicia con public como raíz.

## Estilos con Tailwind CSS

El proyecto utiliza Tailwind CSS 3.

Para instalar las dependencias de compilación:

```bat
npm ci
```

Para generar los estilos:

```bat
npx tailwindcss -i ./assets/css/input.css -o ./assets/css/styles.css --minify
```

Para actualizar la copia publicada:

```bat
copy /Y assets\css\styles.css public\assets\css\styles.css
```

Ejecutar los comandos por separado desde la raíz del proyecto.

La aplicación carga los estilos mediante:

```html
<link rel="stylesheet" href="/assets/css/styles.css">
```

Después de agregar o cambiar clases de Tailwind en las vistas,
regenerar el CSS y actualizar la copia publicada.

## Generador de hashes

Ejecutar desde la raíz del proyecto:

```bat
php utilities/01_generate_password.php
```

La utilidad solicita una contraseña y muestra el hash generado
con password_hash().

La entrada es visible en la terminal. Para demostrar su funcionamiento,
utilizar una contraseña de prueba.

El hash debe asignarse al usuario correspondiente mediante el
procedimiento de administración de usuarios. Esta utilidad no
modifica la base de datos.

## Alcance del módulo de ventas

La venta local registra un producto con la cantidad elegida.
El procedimiento calcula el importe, registra el pago y,
mediante los triggers, descuenta el inventario.

El método de pago es un registro académico:
no procesa cobros con bancos.

El catálogo público permite consultar productos.
No incluye carrito, pagos en línea ni pedidos de clientes.

## Respaldo y restauración

Se requiere Bash y las herramientas MySQL y mysqldump.

Crear el archivo privado config/mysql-backup.cnf:

```ini
[client]
host=localhost
port=3306
user=CUENTA_AUTORIZADA
password="CONFIGURAR_LOCALMENTE"
default-character-set=utf8mb4
```

Sustituir los valores de ejemplo por credenciales locales.
No publicar este archivo.

La cuenta necesita permisos para exportar datos, vistas,
procedimientos, triggers y eventos. La restauración también
requiere permisos de creación e importación.

### Crear un respaldo manual

Desde la raíz del proyecto:

```bash
bash sql/06_backup.sh
```

El script utiliza mysqldump e incluye datos, estructura,
procedimientos, triggers y eventos.

El respaldo se guarda en backups con un nombre que contiene
la fecha, la hora y un identificador adicional.

El script comprueba que el archivo generado no esté vacío
antes de dar por terminado el respaldo.

### Respaldo automático en Windows

Se configuró una tarea diaria llamada
PuntoPapel - Respaldo diario en el Programador de tareas.

La tarea utiliza esta acción:

- Programa: C:\Windows\System32\cmd.exe
- Argumentos: /c C:\laragon\www\PuntoPapel_Parte5\utilities\respaldo_programado.cmd
- Iniciar en: C:\laragon\www\PuntoPapel_Parte5

El archivo utilities/respaldo_programado.cmd configura la ruta
de MySQL y ejecuta sql/06_backup.sh mediante Bash.

Las rutas del CMD y de la tarea deben adaptarse a cada equipo,
incluyendo la ubicación de Bash y la versión instalada de MySQL.

El resultado se registra en:

backups/respaldo_programado.log

Las pruebas de ejecución generaron respaldos y finalizaron
con código 0.

La tarea está configurada para ejecutarse con la sesión del
usuario abierta. Requiere la computadora encendida y MySQL
iniciado a la hora seleccionada.

La tarea de Windows debe crearse en cada equipo; clonar el
repositorio no la registra automáticamente.

### Restaurar en una base de prueba

Desde la raíz del proyecto:

```bash
bash sql/07_restore.sh
```

El script selecciona el respaldo más reciente y crea la base:

puntopapel_prueba_restore

Si esa base ya existe, se detiene sin sobrescribirla.

Después de importar, muestra las tablas y el número de ventas
restauradas.

La prueba realizada mostró 205 ventas tanto en la base original
como en la restaurada. Esta comparación verifica ese conteo;
no sustituye la revisión completa de los datos y objetos.

Antes de utilizar las rutinas restauradas deben revisarse
sus definidores, permisos y referencias a esquemas.

### Procedimiento de recuperación

1. Identificar el incidente y evitar nuevas escrituras sobre los datos afectados.
2. Conservar una copia de los archivos y registros disponibles.
3. Seleccionar un respaldo válido.
4. Restaurarlo primero en un entorno de prueba.
5. Comparar datos, relaciones, vistas, triggers y procedimientos.
6. Revisar definidores, permisos y referencias a esquemas.
7. Planificar la recuperación del entorno principal después de validar la copia.

El script de restauración incluido trabaja sobre una base
de prueba; no reemplaza automáticamente la base principal.

## Pruebas realizadas

- Inicio de sesión y consulta de productos.
- Creación y edición de un producto de prueba.
- Baja lógica del producto conservando el registro.
- Consulta de reportes mediante procedimientos almacenados.
- Registro de venta y descuento de inventario.
- Prueba de rollback por inventario insuficiente.
- Generación de respaldos con mysqldump.
- Ejecución del respaldo mediante el Programador de tareas.
- Restauración en una base de prueba.
- Comparación de 205 ventas originales y 205 restauradas.
- Compilación de Tailwind y comprobación visual del panel.

La instalación completa desde cero en una instancia independiente
todavía debe validarse. La prueba de clonación realizada utilizó
la base de datos local ya configurada.

## Entrega

- Repositorio: https://github.com/vikoosantiago-lang/PuntoPapel
- Manual Técnico en PDF, entregado por separado.

## Habilitar el administrador en una instalación nueva

Después de importar los scripts SQL, generar un hash desde la terminal:

```bat
php utilities/01_generate_password.php
```

Copiar el hash completo y, desde un cliente MySQL conectado como
administrador, ejecutar lo siguiente sustituyendo el marcador:

```sql
USE puntopapel;

UPDATE usuarios
SET password_hash = 'PEGAR_AQUI_EL_HASH_GENERADO'
WHERE username = 'empleado_eq_1';
```

Iniciar sesión en la aplicación con:

- Usuario: empleado_eq_1
- Contraseña: la utilizada para generar el hash.

Los usuarios iniciales con !SIN_LOGIN_WEB no pueden iniciar sesión
hasta que se les asigne un hash válido.

Este procedimiento es para una instalación nueva. No es necesario
repetirlo sobre una cuenta que ya funciona.