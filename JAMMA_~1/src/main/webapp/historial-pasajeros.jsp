<%-- ========================================================================
     historial-pasajeros.jsp — Historial y búsqueda de pasajeros/reservas
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     - Tab 1: lista de pasajeros con N° de reservas y último vuelo
       (agregación COUNT/MAX sobre PASAJERO + RESERVA + VUELO).
       Al hacer clic en "Ver reservas" se recarga la página con
       ?pasajero_id=N y se muestra el detalle usando la VISTA
       V_HISTORIAL_PASAJERO definida en el proyecto de base de datos.
     - Tab 2: búsqueda por nombre, pasaporte o n° de vuelo sobre la misma
       vista, con LIKE insensible a mayúsculas (UPPER) y parámetros ?.
     Página protegida: requiere sesión iniciada.
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, modelo.ConexionOracle" %>
<%
    /* ---------- PROTECCIÓN: solo usuarios con sesión iniciada ---------- */
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");
    if (usuarioSesion == null) {
        response.sendRedirect("login.jsp?error=2");
        return;
    }

    /* Pasajero seleccionado para ver su detalle (tab 1) */
    String pasajeroSel = request.getParameter("pasajero_id");

    /* Criterios de búsqueda (tab 2). Si viene alguno, activamos esa tab. */
    String bNombre    = request.getParameter("buscar_nombre");
    String bPasaporte = request.getParameter("buscar_pasaporte");
    String bVuelo     = request.getParameter("buscar_vuelo");
    boolean hayBusqueda =
           (bNombre    != null && !bNombre.trim().isEmpty())
        || (bPasaporte != null && !bPasaporte.trim().isEmpty())
        || (bVuelo     != null && !bVuelo.trim().isEmpty());
    String tabActiva = hayBusqueda ? "tab-busqueda" : "tab-historial";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Cada página tiene su propio title -->
    <title>JAMMA Airlines — Historial de Pasajeros</title>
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
            <span class="usuario-sesion"><%= usuarioSesion %> (<%= rolSesion %>)</span>
        </div>
    </header>

    <!-- ===== NAVEGACIÓN ===== -->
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

    <!-- ===== CONTENIDO ===== -->
<main>

    <section>
        <h2>Historial de pasajeros</h2>

        <!-- Pestañas -->
        <div class="tabs">
            <button class="tab <%= "tab-historial".equals(tabActiva) ? "activo" : "" %>"
                    onclick="cambiarTab('tab-historial', this)">
                Historial de pasajeros
            </button>
            <button class="tab <%= "tab-busqueda".equals(tabActiva) ? "activo" : "" %>"
                    onclick="cambiarTab('tab-busqueda', this)">
                Busqueda con reserva
            </button>
        </div>

        <!-- ===== TAB: HISTORIAL ===== -->
        <div id="tab-historial" class="tab-contenido <%= "tab-historial".equals(tabActiva) ? "activo" : "" %>">

            <p style="color:var(--texto-suave); margin-bottom:14px;">
                Datos completos de pasajeros y su historial de vuelos.
            </p>

            <div style="margin-bottom:14px; display:flex; gap:10px; align-items:center;">
                <input type="text"
                       id="buscar-pasajero"
                       placeholder="Buscar por nombre, pasaporte o correo..."
                       onkeyup="filtrarTabla('buscar-pasajero', 'tabla-historial')"
                       style="padding:8px 12px; border:1px solid var(--borde);
                              border-radius:4px; font-size:0.9em; width:320px;">
                <span style="font-size:0.82em; color:var(--texto-suave);">Escribe para filtrar</span>
            </div>

            <table id="tabla-historial">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nombre</th>
                        <th>Apellidos</th>
                        <th>Pasaporte/Cedula</th>
                        <th>Telefono</th>
                        <th>Correo</th>
                        <th>N reservas</th>
                        <th>Ultimo vuelo</th>
                        <th>Detalle</th>
                        <%-- Columna editar/eliminar solo para Agente y Admin General --%>
                        <%
                            String rolH = (String) session.getAttribute("rol");
                            boolean puedeEditar = "AGENTE".equals(rolH) || "ADMIN_GENERAL".equals(rolH);
                        %>
                        <% if (puedeEditar) { %>
                            <th>Acciones</th>
                        <% } %>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection cnH = null; Statement stH = null; ResultSet rsH = null;
                    try {
                        cnH = ConexionOracle.getConexion();
                        stH = cnH.createStatement();
                        rsH = stH.executeQuery(
                            "SELECT p.pasajero_id, p.nombre, p.apellidos, p.pasaporte, " +
                            "       p.telefono, p.correo, " +
                            "       COUNT(re.reserva_id) AS num_res, " +
                            "       MAX(TO_CHAR(v.fecha_vuelo,'YYYY-MM-DD') || ' (Vuelo ' || v.num_vuelo || ')') AS ultimo " +
                            "FROM pasajero p " +
                            "LEFT JOIN reserva re ON re.pasajero_id = p.pasajero_id " +
                            "LEFT JOIN vuelo v    ON v.num_vuelo = re.num_vuelo " +
                            "GROUP BY p.pasajero_id, p.nombre, p.apellidos, p.pasaporte, p.telefono, p.correo " +
                            "ORDER BY p.pasajero_id");
                        while (rsH.next()) {
                            long pid = rsH.getLong("pasajero_id");
                            String ult = rsH.getString("ultimo");
                %>
                    <tr>
                        <td><%= pid %></td>
                        <td><%= rsH.getString("nombre") %></td>
                        <td><%= rsH.getString("apellidos") %></td>
                        <td><%= rsH.getString("pasaporte") %></td>
                        <td><%= rsH.getString("telefono") != null ? rsH.getString("telefono") : "—" %></td>
                        <td><%= rsH.getString("correo")   != null ? rsH.getString("correo")   : "—" %></td>
                        <td><%= rsH.getInt("num_res") %></td>
                        <td><%= ult != null ? ult : "Sin vuelos" %></td>
                        <td>
                            <a class="btn btn-secundario"
                               href="historial-pasajeros.jsp?pasajero_id=<%= pid %>#detalle-pasajero">
                                Ver reservas
                            </a>
                        </td>
                        <%-- Botones editar y eliminar — solo Agente y Admin General --%>
                        <% if (puedeEditar) { %>
                        <td>
                            <a class="btn btn-secundario"
                               href="editar-pasajero.jsp?pasajero_id=<%= pid %>"
                               style="margin-right:4px;">
                                Editar
                            </a>
                            <a class="btn btn-peligro"
                               href="eliminar-pasajero.jsp?pasajero_id=<%= pid %>"
                               onclick="return confirm('¿Seguro que deseas eliminar este pasajero?');">
                                Eliminar
                            </a>
                        </td>
                        <% } %>
                    </tr>
                <%
                        }
                    } catch (SQLException e) {
                %>
                    <tr><td colspan="10" class="mensaje-error">
                        No se pudo consultar la base de datos: <%= e.getMessage() %>
                    </td></tr>
                <%
                    } finally {
                        if (rsH != null) try { rsH.close(); } catch (SQLException e) { }
                        if (stH != null) try { stH.close(); } catch (SQLException e) { }
                        if (cnH != null) try { cnH.close(); } catch (SQLException e) { }
                    }
                %>
                </tbody>
            </table>

            <%-- Detalle de reservas del pasajero seleccionado --%>
            <% if (pasajeroSel != null && !pasajeroSel.trim().isEmpty()) { %>
            <div id="detalle-pasajero" style="margin-top:24px;">
                <h3>Reservas del pasajero #<%= pasajeroSel %></h3>
                <table>
                    <thead>
                        <tr>
                            <th>N Reserva</th>
                            <th>Vuelo</th>
                            <th>Fecha</th>
                            <th>Clase</th>
                            <th>Asiento</th>
                            <th>Precio</th>
                            <th>Estado</th>
                            <th>Check-in</th>
                            <th>Tarjeta</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cnD = null; PreparedStatement psD = null; ResultSet rsD = null;
                        try {
                            cnD = ConexionOracle.getConexion();
                            psD = cnD.prepareStatement(
                                "SELECT h.reserva_id, h.num_vuelo, " +
                                "       TO_CHAR(v.fecha_vuelo,'YYYY-MM-DD') AS fecha, " +
                                "       h.clase, h.asiento_asignado, h.precio_pagado, " +
                                "       h.estado_reserva, h.estado_checkin, h.num_tarjeta_embarque " +
                                "FROM v_historial_pasajero h " +
                                "JOIN vuelo v ON v.num_vuelo = h.num_vuelo " +
                                "WHERE h.pasajero_id = ? ORDER BY h.reserva_id");
                            psD.setLong(1, Long.parseLong(pasajeroSel.trim()));
                            rsD = psD.executeQuery();
                            boolean hayDet = false;
                            while (rsD.next()) {
                                hayDet = true;
                    %>
                        <tr>
                            <td><%= rsD.getLong("reserva_id") %></td>
                            <td><%= rsD.getInt("num_vuelo") %></td>
                            <td><%= rsD.getString("fecha") %></td>
                            <td><%= rsD.getString("clase") %></td>
                            <td><%= rsD.getString("asiento_asignado") %></td>
                            <td>$<%= rsD.getBigDecimal("precio_pagado") %></td>
                            <td><%= rsD.getString("estado_reserva") %></td>
                            <td><%= rsD.getString("estado_checkin") %></td>
                            <td><%= rsD.getString("num_tarjeta_embarque") != null
                                    ? rsD.getString("num_tarjeta_embarque") : "—" %></td>
                        </tr>
                    <%
                            }
                            if (!hayDet) {
                    %>
                        <tr><td colspan="9">Este pasajero no tiene reservas registradas.</td></tr>
                    <%
                            }
                        } catch (NumberFormatException e) {
                    %>
                        <tr><td colspan="9" class="mensaje-error">El identificador de pasajero no es valido.</td></tr>
                    <%
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="9" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rsD != null) try { rsD.close(); } catch (SQLException e) { }
                            if (psD != null) try { psD.close(); } catch (SQLException e) { }
                            if (cnD != null) try { cnD.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>
            </div>
            <% } %>

        </div>
        <!-- fin tab-historial -->

        <!-- ===== TAB: BUSQUEDA CON RESERVA ===== -->
        <div id="tab-busqueda" class="tab-contenido <%= "tab-busqueda".equals(tabActiva) ? "activo" : "" %>">

            <p style="color:var(--texto-suave); margin-bottom:14px;">
                Busca clientes que tengan reservas activas o pasadas.
            </p>

            <form class="formulario" method="get" action="historial-pasajeros.jsp"
                  style="display:flex; gap:10px; flex-wrap:wrap; align-items:flex-end; margin-bottom:20px;">
                <div class="form-grupo" style="margin:0; flex:1; min-width:200px;">
                    <label for="buscar_nombre">Nombre o apellido</label>
                    <input type="text" id="buscar_nombre" name="buscar_nombre"
                           placeholder="Ej: Juan Perez"
                           value="<%= bNombre != null ? bNombre : "" %>">
                </div>
                <div class="form-grupo" style="margin:0; flex:1; min-width:180px;">
                    <label for="buscar_pasaporte">Pasaporte / cedula</label>
                    <input type="text" id="buscar_pasaporte" name="buscar_pasaporte"
                           placeholder="Ej: 8-100-2345"
                           value="<%= bPasaporte != null ? bPasaporte : "" %>">
                </div>
                <div class="form-grupo" style="margin:0; flex:1; min-width:180px;">
                    <label for="buscar_vuelo">N de vuelo</label>
                    <input type="number" id="buscar_vuelo" name="buscar_vuelo"
                           placeholder="Ej: 5001"
                           value="<%= bVuelo != null ? bVuelo : "" %>">
                </div>
                <button type="submit" class="btn btn-primario">Buscar</button>
                <a href="historial-pasajeros.jsp" class="btn btn-secundario">Limpiar</a>
            </form>

            <% if (hayBusqueda) { %>
            <div id="resultado-busqueda">
                <h3>Resultado de busqueda</h3>
                <table>
                    <thead>
                        <tr>
                            <th>Pasajero</th>
                            <th>Vuelo</th>
                            <th>Clase</th>
                            <th>Asiento</th>
                            <th>Estado reserva</th>
                            <th>Check-in</th>
                            <th>Tarjeta embarque</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cnB = null; PreparedStatement psB = null; ResultSet rsB = null;
                        try {
                            cnB = ConexionOracle.getConexion();
                            StringBuilder sqlB = new StringBuilder(
                                "SELECT h.nombre || ' ' || h.apellidos AS pasajero, h.num_vuelo, " +
                                "       h.clase, h.asiento_asignado, h.estado_reserva, " +
                                "       h.estado_checkin, h.num_tarjeta_embarque " +
                                "FROM v_historial_pasajero h " +
                                "JOIN pasajero p ON p.pasajero_id = h.pasajero_id " +
                                "WHERE 1 = 1 ");
                            if (bNombre != null && !bNombre.trim().isEmpty())
                                sqlB.append("AND UPPER(h.nombre || ' ' || h.apellidos) LIKE UPPER(?) ");
                            if (bPasaporte != null && !bPasaporte.trim().isEmpty())
                                sqlB.append("AND UPPER(p.pasaporte) LIKE UPPER(?) ");
                            if (bVuelo != null && !bVuelo.trim().isEmpty())
                                sqlB.append("AND h.num_vuelo = ? ");
                            sqlB.append("ORDER BY h.reserva_id");

                            psB = cnB.prepareStatement(sqlB.toString());
                            int j = 1;
                            if (bNombre != null && !bNombre.trim().isEmpty())
                                psB.setString(j++, "%" + bNombre.trim() + "%");
                            if (bPasaporte != null && !bPasaporte.trim().isEmpty())
                                psB.setString(j++, "%" + bPasaporte.trim() + "%");
                            if (bVuelo != null && !bVuelo.trim().isEmpty())
                                psB.setInt(j++, Integer.parseInt(bVuelo.trim()));

                            rsB = psB.executeQuery();
                            boolean hayRes = false;
                            while (rsB.next()) {
                                hayRes = true;
                    %>
                        <tr>
                            <td><%= rsB.getString("pasajero") %></td>
                            <td><%= rsB.getInt("num_vuelo") %></td>
                            <td><%= rsB.getString("clase") %></td>
                            <td><%= rsB.getString("asiento_asignado") %></td>
                            <td><%= rsB.getString("estado_reserva") %></td>
                            <td><%= rsB.getString("estado_checkin") %></td>
                            <td><%= rsB.getString("num_tarjeta_embarque") != null
                                    ? rsB.getString("num_tarjeta_embarque") : "—" %></td>
                        </tr>
                    <%
                            }
                            if (!hayRes) {
                    %>
                        <tr><td colspan="7">No se encontraron reservas con esos criterios.</td></tr>
                    <%
                            }
                        } catch (NumberFormatException e) {
                    %>
                        <tr><td colspan="7" class="mensaje-error">El numero de vuelo debe ser numerico (ej: 5001).</td></tr>
                    <%
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="7" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rsB != null) try { rsB.close(); } catch (SQLException e) { }
                            if (psB != null) try { psB.close(); } catch (SQLException e) { }
                            if (cnB != null) try { cnB.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>
            </div>
            <% } %>

        </div>
        <!-- fin tab-busqueda -->

    </section>

    <%-- Boton de contacto — solo CLIENTE --%>
    <% if ("CLIENTE".equals(session.getAttribute("rol"))) { %>
    <section style="border-top-color:#1abcb8; text-align:center; padding:24px;">
        <h3>Necesitas ayuda con tu reserva?</h3>
        <p style="color:var(--texto-suave); margin:8px 0 16px;">
            Comunicate con un agente de atencion al cliente.
        </p>
        <a href="https://wa.me/50769762725" target="_blank"
           class="btn btn-primario"
           style="background-color:#25d366; font-size:1em; padding:12px 28px;">
            Contactar agente por WhatsApp
        </a>
        <p style="margin-top:10px; font-size:0.82em; color:var(--texto-suave);">
            Tambien puedes llamar al +507 6976-2725
        </p>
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
