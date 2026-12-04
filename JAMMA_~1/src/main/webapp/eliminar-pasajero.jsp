<%-- ========================================================================
     eliminar-pasajero.jsp — Eliminar un pasajero del sistema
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
    boolean puedeEliminar = "AGENTE".equals(rolSesion) || "ADMIN_GENERAL".equals(rolSesion);
    if (!puedeEliminar) {
        response.sendRedirect("index.jsp");
        return;
    }

    String pasajeroId = request.getParameter("pasajero_id");
    String msgTexto   = null;
    String msgClase   = null;
    boolean eliminado = false;

    if (pasajeroId != null && !pasajeroId.trim().isEmpty()) {
        Connection cn = null;
        try {
            cn = ConexionOracle.getConexion();

            /* Verificar si tiene reservas activas antes de eliminar */
            PreparedStatement psCheck = cn.prepareStatement(
                "SELECT COUNT(*) FROM reserva WHERE pasajero_id=? AND estado_reserva<>'CANCELADA'");
            psCheck.setInt(1, Integer.parseInt(pasajeroId));
            ResultSet rsCheck = psCheck.executeQuery();
            rsCheck.next();
            int reservasActivas = rsCheck.getInt(1);
            rsCheck.close(); psCheck.close();

            if (reservasActivas > 0) {
                msgTexto = "No se puede eliminar el pasajero porque tiene " + reservasActivas +
                           " reserva(s) activa(s). Cancela las reservas primero.";
                msgClase = "mensaje-error";
            } else {
                /* Eliminar primero el usuario del sistema si existe */
                PreparedStatement psU = cn.prepareStatement(
                    "DELETE FROM usuario_sistema WHERE pasajero_id=?");
                psU.setInt(1, Integer.parseInt(pasajeroId));
                psU.executeUpdate();
                psU.close();

                /* Eliminar reservas canceladas */
                PreparedStatement psR = cn.prepareStatement(
                    "DELETE FROM reserva WHERE pasajero_id=?");
                psR.setInt(1, Integer.parseInt(pasajeroId));
                psR.executeUpdate();
                psR.close();

                /* Eliminar el pasajero */
                PreparedStatement psP = cn.prepareStatement(
                    "DELETE FROM pasajero WHERE pasajero_id=?");
                psP.setInt(1, Integer.parseInt(pasajeroId));
                int filas = psP.executeUpdate();
                psP.close();

                if (filas > 0) {
                    msgTexto = "Pasajero eliminado correctamente.";
                    msgClase = "mensaje-exito";
                    eliminado = true;
                } else {
                    msgTexto = "No se encontro el pasajero.";
                    msgClase = "mensaje-error";
                }
            }
        } catch (SQLException e) {
            msgTexto = "Error al eliminar: " + e.getMessage();
            msgClase = "mensaje-error";

        } finally {
            if (cn != null) try { cn.close(); } catch (SQLException e) { }
        }
    }

    /* Si se eliminó correctamente redirigir al historial */
    if (eliminado) {
        response.sendRedirect("historial-pasajeros.jsp");
        return;
    }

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
    <title>JAMMA Airlines — Eliminar Pasajero</title>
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
            <h2>Eliminar pasajero</h2>

            <% if (msgTexto != null) { %>
                <div class="<%= msgClase %>"><%= msgTexto %></div>
                <div class="mt-16">
                    <a href="historial-pasajeros.jsp" class="btn btn-primario">
                        Volver al historial
                    </a>
                </div>
            <% } else { %>
                <div class="mensaje-error">
                    No se especifico un pasajero para eliminar.
                </div>
                <div class="mt-16">
                    <a href="historial-pasajeros.jsp" class="btn btn-primario">
                        Volver al historial
                    </a>
                </div>
            <% } %>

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
