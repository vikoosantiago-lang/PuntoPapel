# PuntoPapel

Aplicación de papelería desarrollada con PHP, MySQL, PDO
y Tailwind CSS.

## Funciones

- Inicio y cierre de sesión de empleados.
- Panel con navegación según el rol.
- Consulta de productos activos.
- Historial de las 100 ventas más recientes.
- Registro de una venta local de un producto.
- Consulta de diez reportes mediante procedimientos almacenados.
- Catálogo público sin inicio de sesión.

## Requisitos

- Laragon con PHP 8 o superior y MySQL.
- Extensión pdo_mysql habilitada.
- Base de datos puntopapel preparada con las partes anteriores.
- Cuentas pp3_ y sus permisos configurados.
- Conexión a internet para cargar Tailwind por CDN.

## Ejecución local

1. Iniciar MySQL desde Laragon.
2. Abrir una terminal de Laragon.
3. Ejecutar:

    cd /d C:\laragon\www\PuntoPapel_Parte5
    php -S localhost:8001 -t public

4. Mantener la terminal abierta.
5. Entrar a http://localhost:8001.

La carpeta publicada debe ser public, para que config,
repositories y backups no queden expuestos por este servidor.

## Estructura

- config: conexiones y credenciales locales.
- includes: sesión, permisos, funciones y diseño compartido.
- includes/forms: formularios reutilizables.
- repositories: consultas SQL y llamadas a procedimientos.
- modules: lógica y pantallas de cada módulo.
- modules/auth: inicio y cierre de sesión.
- modules/portal: catálogo público.
- public: archivos de entrada accesibles desde el navegador.
- sql: carpeta destinada a los scripts de instalación.
- utilities: herramientas de mantenimiento.
- backups: carpeta destinada a respaldos.

## Seguridad

Las consultas con datos recibidos usan parámetros preparados.
Los formularios de escritura incluyen token CSRF.
Cada módulo protegido comprueba la sesión y el rol.
Las contraseñas humanas se verifican con password_verify.
Las cuentas técnicas de MySQL se seleccionan según el rol.

No publicar config/secrets.local.php ni respaldos con datos.

## Alcance actual

La venta local registra un producto con la cantidad elegida.
El procedimiento calcula el importe, registra el pago
y descuenta el inventario.

El método de pago es un registro de laboratorio;
no procesa cobros con bancos.

El portal público permite consultar productos.
Todavía no incluye carrito, pagos online ni pedidos de clientes.

## Respaldo y restauración

Se requiere Bash, MySQL y mysqldump disponibles en PATH.

Crear el archivo privado `config/mysql-backup.cnf`:

```ini
[client]
host=localhost
port=3306
user=CUENTA_AUTORIZADA
password="CONFIGURAR_LOCALMENTE"
default-character-set=utf8mb4
```

La cuenta necesita permisos para exportar datos, vistas,
procedimientos, triggers y eventos. Para restaurar también
necesita permisos de creación e importación.

No publicar este archivo ni los respaldos en GitHub.

### Crear un respaldo

Desde la raíz del proyecto:

```bash
bash sql/06_backup.sh
```

El script guarda el respaldo en `backups/`.

### Restaurar en una base de prueba

```bash
bash sql/07_restore.sh
```

Selecciona el respaldo más reciente y crea
`puntopapel_prueba_restore`. Si esa base ya existe,
se detiene sin sobrescribirla.

La prueba realizada mostró 205 ventas tanto en la base
original como en la restaurada. Antes de utilizar las
rutinas restauradas deben revisarse sus definidores,
permisos y referencias a esquemas.

Los scripts se ejecutan manualmente. La programación
automática del respaldo todavía no está configurada.