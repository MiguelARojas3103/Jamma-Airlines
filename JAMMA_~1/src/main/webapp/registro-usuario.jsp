<%-- ========================================================================
     registro-usuario.jsp — Registro de pasajeros y usuarios del sistema
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     POST sobre esta misma página:
       1. INSERT en PASAJERO usando seq_pasajero.NEXTVAL
       2. INSERT en USUARIO_SISTEMA usando seq_usuario.NEXTVAL y
          seq_pasajero.CURRVAL como clave foránea, con la contraseña
          guardada como hash SHA-256.
     Ambos INSERT van en UNA transacción (setAutoCommit(false)): si el
     segundo falla, se hace ROLLBACK y no queda un pasajero "huérfano".
     Los roles del <select> coinciden con el CHECK ck_usuario_rol de la BD.
     La tabla inferior lista los usuarios reales registrados en Oracle.
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, modelo.ConexionOracle, modelo.Seguridad" %>
<%
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");

    /* Mensajes para mostrar el resultado de la operación */
    String msgTexto = null;      // contenido del mensaje
    String msgClase = null;      // "mensaje-exito" o "mensaje-error"

    /* ---------- PROCESAR EL FORMULARIO (solo si llegó por POST) ---------- */
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");

        String nombre    = request.getParameter("nombre");
        String apellidos = request.getParameter("apellidos");
        String pasaporte = request.getParameter("pasaporte");
        String telefono  = request.getParameter("telefono");
        String correo    = request.getParameter("correo");
        String username  = request.getParameter("username");
        String rol       = request.getParameter("rol");
        String pass1     = request.getParameter("password1");
        String pass2     = request.getParameter("password2");

        /* Validaciones del lado del servidor */
        if (nombre == null || nombre.trim().isEmpty() ||
            apellidos == null || apellidos.trim().isEmpty() ||
            pasaporte == null || pasaporte.trim().isEmpty() ||
            username == null || username.trim().isEmpty() ||
            rol == null || rol.trim().isEmpty() ||
            pass1 == null || pass1.length() < 8) {
            msgTexto = "Completa todos los campos obligatorios (contraseña mínimo 8 caracteres).";
            msgClase = "mensaje-error";
        } else if (!pass1.equals(pass2)) {
            msgTexto = "Las contraseñas no coinciden.";
            msgClase = "mensaje-error";
        } else {
            Connection cn = null;
            PreparedStatement psPas = null;
            PreparedStatement psUsu = null;
            try {
                cn = ConexionOracle.getConexion();
                /* Iniciar transacción manual: o se insertan ambos o ninguno */
                cn.setAutoCommit(false);

                /* 1) Insertar el pasajero (la secuencia genera el id) */
                psPas = cn.prepareStatement(
                    "INSERT INTO pasajero (pasajero_id, nombre, apellidos, pasaporte, telefono, correo) " +
                    "VALUES (seq_pasajero.NEXTVAL, ?, ?, ?, ?, ?)");
                psPas.setString(1, nombre.trim());
                psPas.setString(2, apellidos.trim());
                psPas.setString(3, pasaporte.trim());
                psPas.setString(4, telefono == null ? null : telefono.trim());
                psPas.setString(5, correo   == null ? null : correo.trim());
                psPas.executeUpdate();

                /* 2) Insertar su cuenta de acceso, vinculada con CURRVAL
                      y con la contraseña convertida a hash SHA-256 */
                psUsu = cn.prepareStatement(
                    "INSERT INTO usuario_sistema (usuario_id, pasajero_id, username, password_hash, rol, estado) " +
                    "VALUES (seq_usuario.NEXTVAL, seq_pasajero.CURRVAL, ?, ?, ?, 'ACTIVO')");
                psUsu.setString(1, username.trim());
                psUsu.setString(2, Seguridad.sha256(pass1));
                psUsu.setString(3, rol.trim());
                psUsu.executeUpdate();

                cn.commit();   /* Confirmar la transacción completa */
                msgTexto = "Usuario '" + username.trim() + "' registrado correctamente. Ya puede iniciar sesión.";
                msgClase = "mensaje-exito";

            } catch (SQLException e) {
                /* Deshacer los cambios parciales de la transacción */
                if (cn != null) try { cn.rollback(); } catch (SQLException ex) { }

                /* ORA-00001 = violación de UNIQUE (pasaporte o username repetidos) */
                if (e.getErrorCode() == 1) {
                    msgTexto = "El pasaporte o el nombre de usuario ya están registrados.";
                } else {
                    msgTexto = "Error de base de datos: " + e.getMessage();
                }
                msgClase = "mensaje-error";
            } finally {
                if (psUsu != null) try { psUsu.close(); } catch (SQLException e) { }
                if (psPas != null) try { psPas.close(); } catch (SQLException e) { }
                if (cn    != null) try { cn.setAutoCommit(true); cn.close(); } catch (SQLException e) { }
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Cada página tiene su propio title -->
    <title>JAMMA Airlines — Registro de Usuarios</title>
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>

    <!-- ===== HEADER ===== -->
    <header>
        <div class="header-logo">
            <img src="img/logo.png" alt="JAMMA Airlines" 
     			style="height:48px; width:48px; border-radius:50%; object-fit:cover;">
            <div>
                <div class="nombre-aerolinea">JAMMA Airlines</div>
                <div class="slogan">Volando contigo hacia el futuro</div>
            </div>
        </div>
        <div class="header-iconos">
            <a href="https://www.google.com" target="_blank">Buscar</a>
            <% if (usuarioSesion != null) { %>
                <span class="usuario-sesion"><%= usuarioSesion %> (<%= rolSesion %>)</span>
            <% } %>
        </div>
    </header>

    <!-- ===== MENÚ DE NAVEGACIÓN ===== -->
    <%
    String rolNav = (String) session.getAttribute("rol");
    boolean esClienteNav  = "CLIENTE".equals(rolNav);
    boolean esAgenteNav   = "AGENTE".equals(rolNav);
    boolean esAdminOpeNav = "ADMIN_OPERACIONES".equals(rolNav);
    boolean esAdminGenNav = "ADMIN_GENERAL".equals(rolNav);
%>
<nav>
    <ul>
        <li><a href="index.jsp">Home</a></li>
        <%-- Registro solo visible para admins, no para clientes ya registrados --%>
<% if (esAdminGenNav || esAdminOpeNav || esAgenteNav) { %>
    <li><a href="registro-usuario.jsp">Registro</a></li>
<% } %>
        <li><a href="reservas.jsp">Reservas</a></li>

        <%-- Rutas y Aviones: solo Admin Operaciones y Admin General --%>
        <% if (esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="rutas-aviones.jsp">Rutas y Aviones</a></li>
        <% } %>

        <%-- Reportes: solo Admin Operaciones y Admin General --%>
        <% if (esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="reportes.jsp">Reportes</a></li>
        <% } %>

        <%-- Historial: Agente, Admin Operaciones y Admin General --%>
        <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="historial-pasajeros.jsp">Historial</a></li>
        <% } %>

        <li><a href="sobre-nosotros.jsp">Sobre Nosotros</a></li>
        <li><a href="logout.jsp">Salir</a></li>
    </ul>
</nav>

    <!-- ===== CONTENIDO PRINCIPAL ===== -->
    <main>

        <!-- Registro de pasajero + cuenta de acceso -->
        <section>
            <h2>Registro</h2>
            <p style="color:var(--gris-texto); margin-bottom:16px;">
                Complete los datos para registrarse al sistema.
            </p>

            <%-- Mensaje de resultado de la inserción en Oracle --%>
            <% if (msgTexto != null) { %>
                <div class="<%= msgClase %>"><%= msgTexto %></div>
            <% } %>

            <!-- Formulario de registro — tablas PASAJERO y USUARIO_SISTEMA -->
            <form class="formulario" method="post" action="registro-usuario.jsp"
                  onsubmit="return validarPasswords('password1','password2');">

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="nombre">Nombre</label>
                        <input type="text" id="nombre" name="nombre"
                               placeholder="Ej: Juan Carlos" required>
                    </div>
                    <div class="form-grupo">
                        <label for="apellidos">Apellidos</label>
                        <input type="text" id="apellidos" name="apellidos"
                               placeholder="Ej: Pérez López" required>
                    </div>
                </div>

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="pasaporte">Número de pasaporte / cédula</label>
                        <input type="text" id="pasaporte" name="pasaporte"
                               placeholder="Ej: P1234567 o 8-123-4567" required>
                    </div>
                    <div class="form-grupo">
                        <label for="telefono">Teléfono</label>
                        <input type="tel" id="telefono" name="telefono"
                               placeholder="Ej: 6000-0000">
                    </div>
                </div>

                <div class="form-grupo">
                    <label for="correo">Correo electrónico</label>
                    <input type="email" id="correo" name="correo"
                           placeholder="Ej: usuario@correo.com" required>
                </div>

                <hr style="border:none; border-top:1px solid var(--gris-borde); margin:20px 0;">
                <h3 style="margin-bottom:14px;">Datos de acceso al sistema</h3>

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="username">Nombre de usuario</label>
                        <input type="text" id="username" name="username"
                               placeholder="Ej: jperez" required>
                    </div>
                    <div class="form-grupo">
                        <label for="rol">Rol</label>
                        <!-- Los values coinciden con el CHECK ck_usuario_rol de Oracle -->
                        <select id="rol" name="rol" required>
                            <option value="">Seleccione un rol...</option>
                            <option value="CLIENTE">Cliente</option>
                            <option value="AGENTE">Agente de atención al cliente</option>
                            <option value="ADMIN_OPERACIONES">Admin. Operaciones</option>
                            <option value="ADMIN_GENERAL">Admin. General</option>
                        </select>
                    </div>
                </div>

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="password1">Contraseña</label>
                        <input type="password" id="password1" name="password1"
                               placeholder="Mínimo 8 caracteres" required minlength="8">
                    </div>
                    <div class="form-grupo">
                        <label for="password2">Confirmar contraseña</label>
                        <input type="password" id="password2" name="password2"
                               placeholder="Repite la contraseña" required>
                    </div>
                </div>

                <div class="mt-16">
                    <button type="submit" class="btn btn-primario">
                        Registrar usuario
                    </button>
                    <button type="reset" class="btn btn-secundario" style="margin-left:10px;">
                        Limpiar
                    </button>
                </div>

            </form>
        </section>

        <!-- Lista REAL de usuarios registrados (SELECT a Oracle) -->
        <%
    String rolActual = (String) session.getAttribute("rol");
    boolean esAdmin  = "ADMIN_GENERAL".equals(rolActual);
    boolean esAgente = "AGENTE".equals(rolActual);
%>

<% if (esAdmin || esAgente) { %>
<section>
    <h2>Usuarios registrados</h2>

    <!-- Filtro de búsqueda en el navegador -->
    <div style="margin-bottom:12px;">
        <input type="text" placeholder="Buscar por nombre o usuario..."
               onkeyup="filtrarTabla('buscar-usuario', 'tabla-usuarios')"
               id="buscar-usuario"
               style="padding:8px 12px; border:1px solid var(--borde);
                      border-radius:4px; font-size:0.9em; width:280px;">
    </div>

    <table id="tabla-usuarios">
        <thead>
            <tr>
                <th>ID</th>
                <th>Nombre</th>
                <th>Pasaporte/Cédula</th>
                <th>Correo</th>
                <th>Usuario</th>
                <th>Rol</th>
                <th>Estado</th>
            </tr>
        </thead>
        <tbody>
        <%-- Filas generadas dinámicamente desde la base de datos --%>
        <%
            Connection cnL = null;
            Statement  stL = null;
            ResultSet  rsL = null;
            try {
                cnL = ConexionOracle.getConexion();
                stL = cnL.createStatement();
                rsL = stL.executeQuery(
                    "SELECT u.usuario_id, " +
                    "       NVL(p.nombre || ' ' || p.apellidos, '—') AS nombre, " +
                    "       NVL(p.pasaporte, '—') AS pasaporte, " +
                    "       NVL(p.correo, '—')    AS correo, " +
                    "       u.username, u.rol, u.estado " +
                    "FROM   usuario_sistema u " +
                    "LEFT JOIN pasajero p ON p.pasajero_id = u.pasajero_id " +
                    "ORDER BY u.usuario_id");
                while (rsL.next()) {
        %>
            <tr>
                <td><%= rsL.getInt("usuario_id") %></td>
                <td><%= rsL.getString("nombre") %></td>
                <td><%= rsL.getString("pasaporte") %></td>
                <td><%= rsL.getString("correo") %></td>
                <td><%= rsL.getString("username") %></td>
                <td><%= rsL.getString("rol") %></td>
                <td><%= rsL.getString("estado") %></td>
            </tr>
        <%
                }
            } catch (SQLException e) {
        %>
            <tr><td colspan="7" class="mensaje-error">
                No se pudo consultar la base de datos: <%= e.getMessage() %>
            </td></tr>
        <%
            } finally {
                if (rsL != null) try { rsL.close(); } catch (SQLException e) { }
                if (stL != null) try { stL.close(); } catch (SQLException e) { }
                if (cnL != null) try { cnL.close(); } catch (SQLException e) { }
            }
        %>
        </tbody>
    </table>

</section>
<% } %>

    </main>

    <!-- ===== FOOTER ===== -->
    <footer>
        <div class="footer-interno">
            <nav class="footer-nav">
                <a href="index.jsp">Home</a>
                <%-- Registro: solo staff --%>
                <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
                    <a href="registro-usuario.jsp">Registro</a>
                <% } %>
                <a href="reservas.jsp">Reservas</a>
                <%-- Rutas y Aviones: solo Admin Operaciones y Admin General --%>
                <% if (esAdminOpeNav || esAdminGenNav) { %>
                    <a href="rutas-aviones.jsp">Rutas y Aviones</a>
                <% } %>
                <%-- Reportes: solo Admin Operaciones y Admin General --%>
                <% if (esAdminOpeNav || esAdminGenNav) { %>
                    <a href="reportes.jsp">Reportes</a>
                <% } %>
                <%-- Historial: Agente, Admin Operaciones y Admin General --%>
                <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
                    <a href="historial-pasajeros.jsp">Historial</a>
                <% } %>
                <a href="sobre-nosotros.jsp">Sobre Nosotros</a>
            </nav>
            <p class="footer-copyright">2025 JAMMA Airlines. Todos los derechos reservados.</p>
            <div class="footer-logout">
                <a href="logout.jsp">Cerrar sesion</a>
            </div>
        </div>
    </footer>

    <script src="js/scripts.js"></script>
</body>
</html>
