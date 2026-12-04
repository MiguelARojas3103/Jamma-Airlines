<%-- ========================================================================
     reportes.jsp — Panel de reportes de vuelos (Administrador General)
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     Todos los datos salen de Oracle en tiempo real:
       - KPIs de la parte superior: consultas de agregación (COUNT/SUM).
       - Tabla de ocupación: vista V_OCUPACION_VUELOS del proyecto de BD,
         y el porcentaje se obtiene llamando a la FUNCIÓN PL/SQL
         f_calcular_ocupacion(num_vuelo) directamente dentro del SELECT.
       - Reporte de reservas por clase: GROUP BY sobre RESERVA.
     Los filtros (fechas y estado) se aplican con PreparedStatement.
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

    /* Filtros recibidos por GET (pueden venir vacíos) */
    String fDesde  = request.getParameter("fecha_desde");
    String fHasta  = request.getParameter("fecha_hasta");
    String fEstado = request.getParameter("estado_vuelo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Cada página tiene su propio title -->
    <title>JAMMA Airlines — Reportes</title>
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

        <!-- Tarjetas de resumen estadístico (KPIs desde la BD) -->
        <section>
            <h2>Panel de reportes de vuelos</h2>
            <p style="color:var(--gris-texto); margin-bottom:16px;">
                Vista general del estado de operaciones. Datos en tiempo real desde Oracle.
            </p>

            <%
                /* Los cuatro indicadores se calculan en una sola consulta */
                long vuelosHoy = 0, resConfirmadas = 0, vuelosCancel = 0;
                java.math.BigDecimal ingresos = java.math.BigDecimal.ZERO;
                Connection cnK = null; Statement stK = null; ResultSet rsK = null;
                try {
                    cnK = ConexionOracle.getConexion();
                    stK = cnK.createStatement();
                    rsK = stK.executeQuery(
                        "SELECT (SELECT COUNT(*) FROM vuelo WHERE fecha_vuelo = TRUNC(SYSDATE)) AS hoy, " +
                        "       (SELECT COUNT(*) FROM reserva WHERE estado_reserva = 'CONFIRMADA') AS conf, " +
                        "       (SELECT NVL(SUM(precio_pagado),0) FROM reserva WHERE estado_reserva = 'CONFIRMADA') AS ing, " +
                        "       (SELECT COUNT(*) FROM vuelo WHERE estado_vuelo = 'CANCELADO') AS canc " +
                        "FROM dual");
                    if (rsK.next()) {
                        vuelosHoy      = rsK.getLong("hoy");
                        resConfirmadas = rsK.getLong("conf");
                        ingresos       = rsK.getBigDecimal("ing");
                        vuelosCancel   = rsK.getLong("canc");
                    }
                } catch (SQLException e) {
                    /* Si falla, las tarjetas muestran 0 y la tabla de abajo
                       reportará el detalle del error */
                } finally {
                    if (rsK != null) try { rsK.close(); } catch (SQLException e) { }
                    if (stK != null) try { stK.close(); } catch (SQLException e) { }
                    if (cnK != null) try { cnK.close(); } catch (SQLException e) { }
                }
            %>
            <div class="stats-grid">
                <div class="stat-card">
                    <span class="stat-numero"><%= vuelosHoy %></span>
                    <span class="stat-etiqueta">Vuelos hoy</span>
                </div>
                <div class="stat-card">
                    <span class="stat-numero"><%= resConfirmadas %></span>
                    <span class="stat-etiqueta">Reservas confirmadas</span>
                </div>
                <div class="stat-card">
                    <span class="stat-numero">$<%= ingresos %></span>
                    <span class="stat-etiqueta">Ingresos por reservas</span>
                </div>
                <div class="stat-card">
                    <span class="stat-numero"><%= vuelosCancel %></span>
                    <span class="stat-etiqueta">Vuelos cancelados</span>
                </div>
            </div>

        </section>

        <!-- Filtro y tabla de ocupación por vuelo -->
        <section>
            <h2>Ocupación e ingresos por vuelo</h2>

            <!-- Filtros de búsqueda (se procesan en el servidor) -->
            <form class="formulario" method="get" action="reportes.jsp"
                  style="display:flex; gap:12px; flex-wrap:wrap; align-items:flex-end; margin-bottom:16px;">

                <div class="form-grupo" style="margin:0;">
                    <label for="fecha_desde">Fecha desde</label>
                    <input type="date" id="fecha_desde" name="fecha_desde"
                           value="<%= fDesde != null ? fDesde : "" %>" style="width:160px;">
                </div>
                <div class="form-grupo" style="margin:0;">
                    <label for="fecha_hasta">Fecha hasta</label>
                    <input type="date" id="fecha_hasta" name="fecha_hasta"
                           value="<%= fHasta != null ? fHasta : "" %>" style="width:160px;">
                </div>
                <div class="form-grupo" style="margin:0;">
                    <label for="estado_vuelo">Estado</label>
                    <!-- Values del CHECK ck_vuelo_estado -->
                    <select id="estado_vuelo" name="estado_vuelo" style="width:160px;">
                        <option value="">Todos</option>
                        <option value="PROGRAMADO" <%= "PROGRAMADO".equals(fEstado)  ? "selected" : "" %>>Programado</option>
                        <option value="EN_TIEMPO"  <%= "EN_TIEMPO".equals(fEstado)   ? "selected" : "" %>>En tiempo</option>
                        <option value="DEMORADO"   <%= "DEMORADO".equals(fEstado)    ? "selected" : "" %>>Demorado</option>
                        <option value="ABORDANDO"  <%= "ABORDANDO".equals(fEstado)   ? "selected" : "" %>>Abordando</option>
                        <option value="CANCELADO"  <%= "CANCELADO".equals(fEstado)   ? "selected" : "" %>>Cancelado</option>
                        <option value="COMPLETADO" <%= "COMPLETADO".equals(fEstado)  ? "selected" : "" %>>Completado</option>
                    </select>
                </div>

                <button type="submit" class="btn btn-primario">Buscar</button>
                <a href="reportes.jsp" class="btn btn-secundario">Ver todos</a>
            </form>

            <!-- Tabla generada desde V_OCUPACION_VUELOS + f_calcular_ocupacion -->
            <table id="tabla-vuelos-reporte">
                <thead>
                    <tr>
                        <th>N° Vuelo</th>
                        <th>Ruta</th>
                        <th>Aeronave</th>
                        <th>Fecha</th>
                        <th>Salida</th>
                        <th>Reservas</th>
                        <th>Capacidad</th>
                        <th>% Ocupación</th>
                        <th>Ingresos</th>
                        <th>Estado</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection cnT = null; PreparedStatement psT = null; ResultSet rsT = null;
                    try {
                        cnT = ConexionOracle.getConexion();

                        /* La consulta une la VISTA del proyecto de BD con las
                           tablas de contexto y llama a la FUNCIÓN PL/SQL
                           f_calcular_ocupacion en la lista SELECT. */
                        StringBuilder sql = new StringBuilder(
                            "SELECT o.num_vuelo, " +
                            "       ao.codigo_iata || ' → ' || ad.codigo_iata AS ruta, " +
                            "       o.matricula, TO_CHAR(o.fecha_vuelo,'YYYY-MM-DD') AS fecha, " +
                            "       h.hora_salida_std, o.reservas_confirmadas, o.capacidad_total, " +
                            "       f_calcular_ocupacion(o.num_vuelo) AS pct, " +
                            "       o.ingresos, v.estado_vuelo " +
                            "FROM v_ocupacion_vuelos o " +
                            "JOIN vuelo v      ON v.num_vuelo = o.num_vuelo " +
                            "JOIN horario h    ON h.horario_id = v.horario_id " +
                            "JOIN ruta r       ON r.ruta_id = h.ruta_id " +
                            "JOIN aeropuerto ao ON ao.codigo_iata = r.cod_iata_origen " +
                            "JOIN aeropuerto ad ON ad.codigo_iata = r.cod_iata_destino " +
                            "WHERE 1 = 1 ");

                        /* Filtros dinámicos SIEMPRE con parámetros ? */
                        if (fDesde != null && !fDesde.isEmpty())
                            sql.append("AND o.fecha_vuelo >= TO_DATE(?,'YYYY-MM-DD') ");
                        if (fHasta != null && !fHasta.isEmpty())
                            sql.append("AND o.fecha_vuelo <= TO_DATE(?,'YYYY-MM-DD') ");
                        if (fEstado != null && !fEstado.isEmpty())
                            sql.append("AND v.estado_vuelo = ? ");
                        sql.append("ORDER BY o.fecha_vuelo, o.num_vuelo");

                        psT = cnT.prepareStatement(sql.toString());
                        int i = 1;
                        if (fDesde != null && !fDesde.isEmpty())  psT.setString(i++, fDesde);
                        if (fHasta != null && !fHasta.isEmpty())  psT.setString(i++, fHasta);
                        if (fEstado != null && !fEstado.isEmpty()) psT.setString(i++, fEstado);

                        rsT = psT.executeQuery();
                        boolean hayFilas = false;
                        while (rsT.next()) {
                            hayFilas = true;
                %>
                    <tr>
                        <td><%= rsT.getInt("num_vuelo") %></td>
                        <td><%= rsT.getString("ruta") %></td>
                        <td><%= rsT.getString("matricula") %></td>
                        <td><%= rsT.getString("fecha") %></td>
                        <td><%= rsT.getString("hora_salida_std") %></td>
                        <td><%= rsT.getInt("reservas_confirmadas") %></td>
                        <td><%= rsT.getInt("capacidad_total") %></td>
                        <td><%= rsT.getBigDecimal("pct") %> %</td>
                        <td>$<%= rsT.getBigDecimal("ingresos") %></td>
                        <td><%= rsT.getString("estado_vuelo") %></td>
                    </tr>
                <%
                        }
                        if (!hayFilas) {
                %>
                    <tr><td colspan="10">No hay vuelos que cumplan el filtro.</td></tr>
                <%
                        }
                    } catch (SQLException e) {
                %>
                    <tr><td colspan="10" class="mensaje-error">
                        No se pudo consultar la base de datos: <%= e.getMessage() %>
                    </td></tr>
                <%
                    } finally {
                        if (rsT != null) try { rsT.close(); } catch (SQLException e) { }
                        if (psT != null) try { psT.close(); } catch (SQLException e) { }
                        if (cnT != null) try { cnT.close(); } catch (SQLException e) { }
                    }
                %>
                </tbody>
            </table>

        </section>

        <!-- Reporte de reservas por clase (GROUP BY en Oracle) -->
        <section>
            <h2>Reservas por clase</h2>

            <table>
                <thead>
                    <tr>
                        <th>Clase</th>
                        <th>Total reservas</th>
                        <th>Confirmadas</th>
                        <th>Canceladas</th>
                        <th>Ingresos (confirmadas)</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection cnC = null; Statement stC = null; ResultSet rsC = null;
                    try {
                        cnC = ConexionOracle.getConexion();
                        stC = cnC.createStatement();
                        rsC = stC.executeQuery(
                            "SELECT clase, COUNT(*) AS total, " +
                            "       COUNT(CASE WHEN estado_reserva = 'CONFIRMADA' THEN 1 END) AS conf, " +
                            "       COUNT(CASE WHEN estado_reserva = 'CANCELADA'  THEN 1 END) AS canc, " +
                            "       NVL(SUM(CASE WHEN estado_reserva = 'CONFIRMADA' THEN precio_pagado END),0) AS ing " +
                            "FROM reserva GROUP BY clase ORDER BY clase");
                        while (rsC.next()) {
                %>
                    <tr>
                        <td><%= rsC.getString("clase") %></td>
                        <td><%= rsC.getInt("total") %></td>
                        <td><%= rsC.getInt("conf") %></td>
                        <td><%= rsC.getInt("canc") %></td>
                        <td>$<%= rsC.getBigDecimal("ing") %></td>
                    </tr>
                <%
                        }
                    } catch (SQLException e) {
                %>
                    <tr><td colspan="5" class="mensaje-error"><%= e.getMessage() %></td></tr>
                <%
                    } finally {
                        if (rsC != null) try { rsC.close(); } catch (SQLException e) { }
                        if (stC != null) try { stC.close(); } catch (SQLException e) { }
                        if (cnC != null) try { cnC.close(); } catch (SQLException e) { }
                    }
                %>
                </tbody>
            </table>

        </section>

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
