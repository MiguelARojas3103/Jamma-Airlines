<%-- ========================================================================
     editar-pasajero.jsp — Editar datos de un pasajero
     Solo accesible para AGENTE y ADMIN_GENERAL
     JAMMA Airlines — Proyecto Final Programación de Software II
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, modelo.ConexionOracle" %>
<%
    /* --- Protección: solo AGENTE y ADMIN_GENERAL --- */
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");
    if (usuarioSesion == null) {
        response.sendRedirect("login.jsp?error=2");
        return;
    }
    boolean puedeEditar = "AGENTE".equals(rolSesion) || "ADMIN_GENERAL".equals(rolSesion);
    if (!puedeEditar) {
        response.sendRedirect("index.jsp");
        return;
    }

    String pasajeroId = request.getParameter("pasajero_id");
    String msgTexto   = null;
    String msgClase   = null;

    /* --- Procesar el formulario de edición --- */
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String nombre    = request.getParameter("nombre");
        String apellidos = request.getParameter("apellidos");
        String pasaporte = request.getParameter("pasaporte");
        String telefono  = request.getParameter("telefono");
        String correo    = request.getParameter("correo");
        pasajeroId       = request.getParameter("pasajero_id");

        Connection cn = null;
        try {
            cn = ConexionOracle.getConexion();
            PreparedStatement ps = cn.prepareStatement(
                "UPDATE pasajero SET nombre=?, apellidos=?, pasaporte=?, " +
                "telefono=?, correo=? WHERE pasajero_id=?");
            ps.setString(1, nombre);
            ps.setString(2, apellidos);
            ps.setString(3, pasaporte);
            ps.setString(4, telefono);
            ps.setString(5, correo);
            ps.setInt(6, Integer.parseInt(pasajeroId));
            int filas = ps.executeUpdate();
            ps.close();
            if (filas > 0) {
                msgTexto = "Pasajero actualizado correctamente.";
                msgClase = "mensaje-exito";
            } else {
                msgTexto = "No se encontro el pasajero.";
                msgClase = "mensaje-error";
            }
        } catch (SQLException e) {
            msgTexto = "Error al actualizar: " + e.getMessage();
            msgClase = "mensaje-error";
        } finally {
            if (cn != null) try { cn.close(); } catch (SQLException e) { }
        }
    }

    /* --- Variables del rol para navbar --- */
    String rolNav     = (String) session.getAttribute("rol");
    boolean esClienteNav  = "CLIENTE".equals(rolNav);
    boolean esAgenteNav   = "AGENTE".equals(rolNav);
    boolean esAdminOpeNav = "ADMIN_OPERACIONES".equals(rolNav);
    boolean esAdminGenNav = "ADMIN_GENERAL".equals(rolNav);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JAMMA Airlines — Editar Pasajero</title>
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>

    <header>
        <div class="header-logo">
            <div style="width:48px;height:48px;border-radius:50%;background-color:#1e2d6b;overflow:hidden;display:flex;align-items:center;justify-content:center;">
                <img src="img/logo.png" alt="JAMMA Airlines" style="height:40px;width:40px;object-fit:contain;">
            </div>
            <div>
                <div class="nombre-aerolinea">JAMMA Airlines</div>
                <div class="slogan">Hub de las Americas · Panama</div>
            </div>
        </div>
        <div class="header-iconos">
            <a href="https://www.google.com" target="_blank">Buscar</a>
            <a href="#">Facebook</a><a href="#">Instagram</a><a href="#">Twitter</a>
            <span class="usuario-sesion"><%= usuarioSesion %> · <%= rolSesion %></span>
        </div>
    </header>

    <nav><ul>
        <li><a href="index.jsp">Home</a></li>
        <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="registro-usuario.jsp">Registro</a></li>
        <% } %>
        <li><a href="reservas.jsp">Reservas</a></li>
        <% if (esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="rutas-aviones.jsp">Rutas y Aviones</a></li>
            <li><a href="reportes.jsp">Reportes</a></li>
        <% } %>
        <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
            <li><a href="historial-pasajeros.jsp" class="activo">Historial</a></li>
        <% } %>
        <li><a href="sobre-nosotros.jsp">Sobre Nosotros</a></li>
        <li><a href="logout.jsp">Salir</a></li>
    </ul></nav>

    <main>
        <section>
            <h2>Editar datos del pasajero</h2>

            <% if (msgTexto != null) { %>
                <div class="<%= msgClase %>"><%= msgTexto %></div>
            <% } %>

            <%-- Cargar datos actuales del pasajero --%>
            <%
                Connection cnL = null; PreparedStatement psL = null; ResultSet rsL = null;
                String vNombre = "", vApellidos = "", vPasaporte = "", vTelefono = "", vCorreo = "";
                try {
                    cnL = ConexionOracle.getConexion();
                    psL = cnL.prepareStatement(
                        "SELECT nombre, apellidos, pasaporte, telefono, correo " +
                        "FROM pasajero WHERE pasajero_id=?");
                    psL.setInt(1, Integer.parseInt(pasajeroId));
                    rsL = psL.executeQuery();
                    if (rsL.next()) {
                        vNombre    = rsL.getString("nombre")    != null ? rsL.getString("nombre")    : "";
                        vApellidos = rsL.getString("apellidos") != null ? rsL.getString("apellidos") : "";
                        vPasaporte = rsL.getString("pasaporte") != null ? rsL.getString("pasaporte") : "";
                        vTelefono  = rsL.getString("telefono")  != null ? rsL.getString("telefono")  : "";
                        vCorreo    = rsL.getString("correo")    != null ? rsL.getString("correo")    : "";
                    }
                } catch (SQLException e) {
            %><div class="mensaje-error">Error al cargar datos: <%= e.getMessage() %></div><%
                } finally {
                    if (rsL != null) try { rsL.close(); } catch (SQLException e) { }
                    if (psL != null) try { psL.close(); } catch (SQLException e) { }
                    if (cnL != null) try { cnL.close(); } catch (SQLException e) { }
                }
            %>

            <form class="formulario" method="post" action="editar-pasajero.jsp">
                <input type="hidden" name="pasajero_id" value="<%= pasajeroId %>">

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="nombre">Nombre</label>
                        <input type="text" id="nombre" name="nombre"
                               value="<%= vNombre %>" required>
                    </div>
                    <div class="form-grupo">
                        <label for="apellidos">Apellidos</label>
                        <input type="text" id="apellidos" name="apellidos"
                               value="<%= vApellidos %>" required>
                    </div>
                </div>

                <div class="form-fila">
                    <div class="form-grupo">
                        <label for="pasaporte">Pasaporte / Cedula</label>
                        <input type="text" id="pasaporte" name="pasaporte"
                               value="<%= vPasaporte %>" required>
                    </div>
                    <div class="form-grupo">
                        <label for="telefono">Telefono</label>
                        <input type="tel" id="telefono" name="telefono"
                               value="<%= vTelefono %>">
                    </div>
                </div>

                <div class="form-grupo">
                    <label for="correo">Correo electronico</label>
                    <input type="email" id="correo" name="correo"
                           value="<%= vCorreo %>">
                </div>

                <div class="mt-16">
                    <button type="submit" class="btn btn-primario">Guardar cambios</button>
                    <a href="historial-pasajeros.jsp" class="btn btn-secundario"
                       style="margin-left:10px;">Cancelar</a>
                </div>
            </form>

        </section>
    </main>

    <footer>
        <div class="footer-interno">
            <nav class="footer-nav">
                <a href="index.jsp">Home</a>
                <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
                    <a href="registro-usuario.jsp">Registro</a>
                <% } %>
                <a href="reservas.jsp">Reservas</a>
                <% if (esAdminOpeNav || esAdminGenNav) { %>
                    <a href="rutas-aviones.jsp">Rutas y Aviones</a>
                    <a href="reportes.jsp">Reportes</a>
                <% } %>
                <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
                    <a href="historial-pasajeros.jsp">Historial</a>
                <% } %>
                <a href="sobre-nosotros.jsp">Sobre Nosotros</a>
            </nav>
            <p class="footer-copyright">2025 JAMMA Airlines. Todos los derechos reservados.</p>
            <div class="footer-logout"><a href="logout.jsp">Cerrar sesion</a></div>
        </div>
    </footer>

    <script src="js/scripts.js"></script>
</body>
</html>
