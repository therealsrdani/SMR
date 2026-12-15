INTRANET - ESPACIO PRIVADO DE EQUIPO
====================================

DESCRIPCION
-----------
Aplicacion interna de demostracion para consultar avisos, horarios y productos,
y para tramitar solicitudes de vacaciones o permisos. El acceso comienza en
../Web 1.0/index.html. Tras iniciar sesion correctamente, login.php abre
index.html.

REQUISITOS Y ARRANQUE
---------------------
Se necesita PHP con las extensiones mysqli, fileinfo, zip y dom, y
MySQL/MariaDB. Desde la carpeta ERRONKA 2 puedes iniciar el servidor integrado
de PHP:

  php -S localhost:8000

Abre http://localhost:8000/Web%201.0/index.html para iniciar sesion. No abras
los HTML directamente con file://: el login y las funciones de datos dependen
de PHP. La tabla usuarios debe existir previamente y tener id, usuario,
password, nombre y rol. password debe contener un hash compatible con
password_verify. El proyecto no crea usuarios ni proporciona credenciales de
demostracion. Para las imagenes, configura upload_max_filesize en al menos 5M
y post_max_size por encima de ese valor (por ejemplo, 6M).
Para la documentación, configura upload_max_filesize en al menos 20M y
post_max_size por encima de ese valor (por ejemplo, 25M).

La conexion esta configurada por defecto para localhost, usuario root,
contrasena vacia y base empresa. Ajusta los parametros en
../Web 1.0/login.php, app.php y api.php segun tu instalacion.

BASE DE DATOS
-------------
En MySQL/MariaDB, crea o selecciona la base empresa y ejecuta:
- gestion.sql: crea las tablas productos, horarios y documentos.
- solicitudes.sql: crea solicitudes_ausencia y mensajes_solicitud.

Si ya tenias una tabla solicitudes_ausencia de una version anterior, revisa
actualizar_solicitudes.sql y ejecutalo una sola vez para incorporar los cambios
necesarios. No ejecutes una migracion sin revisar antes el estado de la base.

PAGINAS Y FUNCIONES
-------------------
- index.html: inicio con navegacion lateral, encabezado, tablón de anuncios y
  accesos rapidos; contiene textos de ejemplo.
- portal.html: redirige al inicio para mantener compatibilidad con enlaces
  anteriores.
- solicitudes.html: formulario para enviar solicitudes de ausencia.
- mis-solicitudes.html: historial, estado y conversacion de las solicitudes
  propias.
- respuestas.html: panel de solicitudes para el rol Director, con resumen,
  graficos, lista y gestion del estado y los mensajes. respuestas.php mantiene
  un acceso protegido compatible con enlaces anteriores.
- horarios.html: consulta y gestion de horarios por equipo.
- productos.html: catalogo con busqueda y gestion de productos. Las imagenes
  se seleccionan desde el dispositivo y se guardan en Intranet/uploads/productos;
  PHP necesita permiso de escritura en esa carpeta. La ruta se guarda en la
  base de datos para que todos los usuarios de la misma instalacion vean la
  misma imagen. En despliegues con varios servidores, esa carpeta debe ser un
  almacenamiento compartido y persistente.
- documentacion.html: apartado de documentación con la misma navegación y
  encabezado que el resto de páginas. documentacion.js carga la vista y documentacion.php gestiona los
  datos y acciones de la biblioteca de documentos PDF, DOCX, ODT y ODS. Solo Admin
  puede subir o eliminar; los archivos se almacenan fuera del directorio web
  en kalvex-private-documents (junto al directorio publico) y se sirven mediante
  documento.php. DOCX, ODT y ODS se previsualizan como texto extraido y PDF usa el
  visor integrado del navegador. Guest ve solo la mitad inicial en la
  previsualizacion. El usuario del servidor necesita permiso de escritura. En
  despliegues con varios servidores, configura ese almacenamiento como una
  carpeta compartida.
- equipo.html: presentacion del equipo fundador y espacios para inversores,
  promotores y colaboradores.
- styles.css: estilos compartidos de las paginas de la intranet.
- auth.php y app.php: sirven JavaScript de la aplicacion y conectan las acciones
  de la interfaz con PHP.
- api.php: operaciones de datos y comprobaciones de permisos.
- logout.php: cierra la sesion y vuelve al portal publico.

SOLICITUDES Y PERMISOS
----------------------
Las solicitudes quedan asociadas al usuario autenticado y guardan tipo, fechas,
comentarios, estado y fecha de envio. Comienzan como «Enviada» y solo se
permiten mensajes mientras estan en revision. Admin, Director Ejecutivo y
Director pueden ver todas las solicitudes, responder y cambiar su estado;
Recursos Humanos puede verlas todas y responder, pero no cambiar su estado.
Los demas usuarios solo pueden consultar y responder sus propias solicitudes.

Los permisos se definen en permissions.php y se verifican en api.php; auth.php
y los atributos data-role-allow de las paginas controlan la interfaz:
- Admin y Director Ejecutivo: permisos de gestion existentes; solo Admin
  puede gestionar la documentación.
- Recursos Humanos: consultar y responder todas las solicitudes, y crear
  horarios; no puede cambiar estados ni editar o borrar horarios.
- Empleado: crear y editar productos; no puede borrarlos.
- Guest: solo consultar, sin crear solicitudes ni enviar mensajes.
- Director y Gerente: conservan sus permisos anteriores.
- Cliente: solo consulta.
- Documentación: todos los roles autenticados pueden previsualizar y descargar,
  excepto Guest, que solo ve la mitad inicial y no puede descargar. Solo Admin
  puede subir o eliminar.

Asigna uno de estos nombres en la columna usuarios.rol, respetando el texto del
rol, por ejemplo: UPDATE usuarios SET rol = 'Recursos Humanos' WHERE usuario =
'nombre_de_usuario';. Las operaciones del servidor comprueban los permisos,
ademas de ocultar o mostrar controles en la interfaz.

PERSONALIZACION Y LIMITACIONES
------------------------------
Sustituye los textos entre corchetes de las paginas por informacion real de la
empresa. En productos.html puedes completar o cambiar las condiciones y datos
del catalogo; las imagenes se cargan desde el dispositivo al crear o editar un
producto. Los avisos y horarios deben mantenerse actualizados.
En equipo.html puedes actualizar los perfiles y completar las URLs de la red
de apoyo.

Las paginas principales son HTML estaticos: la comprobacion de sesion en estas
paginas se apoya en JavaScript. No las consideres una barrera suficiente para
proteger contenido confidencial; las operaciones PHP si deben validar la
sesion y los permisos en el servidor. No uses esta maqueta para proteger
informacion real sin revisar y reforzar la seguridad del servidor.

Algunas fotografias y tipografias pueden depender de servicios externos y
necesitar conexion a Internet. Para mas informacion sobre el conjunto del
proyecto, consulta ../README.txt.
