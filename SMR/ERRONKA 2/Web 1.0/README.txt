WEB 1.0 - PORTAL PUBLICO
========================

DESCRIPCION
-----------
Portal publico de Pixie. Presenta una pagina de inicio con secciones de
informacion del proyecto y contacto, navegacion entre paginas y un formulario
de acceso para empleados que conduce a la intranet.

ARCHIVOS PRINCIPALES
--------------------
- index.html, proyecto.html, contacto.html y acceso.html: paginas independientes
  con cabecera, navegacion, contenido y pie compartidos.
- equipo.html: presentacion del equipo con la misma cabecera, navegacion y pie.
- login.php: valida las credenciales contra la tabla usuarios y sirve tambien
  el JavaScript utilizado por el formulario de acceso.
- img/: logotipos y otros recursos graficos.

REQUISITOS Y ARRANQUE
---------------------
Para usar el portal completo, incluido el acceso de empleados, sirve el
proyecto con un servidor web que ejecute PHP. El formulario consulta MySQL o
MariaDB; no funciona abriendo index.html directamente con file://.

Desde la carpeta ERRONKA 3 puedes arrancar el servidor de desarrollo de PHP:

  php -S localhost:8000

Abre despues:

  http://localhost:8000/Web%201.0/index.html

La autenticacion requiere la base de datos empresa y una tabla usuarios con
las columnas id, usuario, password, nombre y rol. La contrasena debe estar
guardada como hash compatible con password_verify. No se incluyen usuarios
ni credenciales de demostracion.

CONFIGURACION Y PERSONALIZACION
-------------------------------
La conexion a la base de datos esta definida en login.php: por defecto usa
localhost, usuario root, contrasena vacia y base empresa. Cambia esos valores
para ajustarlos a tu entorno.

Modifica los textos de las paginas para completar la informacion real de la
empresa. Cambia los recursos en img/ si quieres usar otros logotipos o imagenes.
En equipo.html puedes actualizar los perfiles y completar las URLs de la red
de apoyo. El formulario de acceso de acceso.html se envia a login.php y, si las
credenciales son validas, redirige a ../Intranet/index.html.

Para una descripcion del proyecto completo y de la intranet, consulta
../README.txt e ../Intranet/README.txt.
