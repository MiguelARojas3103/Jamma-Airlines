<%-- ========================================================================
     rutas-aviones.jsp — Gestión de rutas, aeronaves, horarios y vuelos
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     Cuatro pestañas, cada una con su formulario (INSERT con secuencias de
     Oracle) y su tabla (SELECT en vivo). Todos los <select> usan EXACTAMENTE
     los valores permitidos por los CHECK de la base de datos:
        aeronave.estado_operativo → ACTIVO / EN_MANTENIMIENTO / RETIRADO
        vuelo.estado_vuelo        → PROGRAMADO / EN_TIEMPO / DEMORADO /
                                    ABORDANDO / CANCELADO / COMPLETADO
        horario_dia.dia_semana    → LUN / MAR / MIE / JUE / VIE / SAB / DOM
     El número de vuelo NO se escribe a mano: lo genera seq_vuelo.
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

    String msgTexto  = null;
    String msgClase  = null;
    String tabActiva = "tab-rutas";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        Connection cn = null;
        try {
            cn = ConexionOracle.getConexion();

            /* ================= NUEVA RUTA ================= */
            if ("ruta".equals(accion)) {
                PreparedStatement ps = cn.prepareStatement(
                    "INSERT INTO ruta (ruta_id, cod_iata_origen, cod_iata_destino, duracion_estimada_min) " +
                    "VALUES (seq_ruta.NEXTVAL, ?, ?, ?)");
                ps.setString(1, request.getParameter("origen"));
                ps.setString(2, request.getParameter("destino"));
                ps.setInt(3, Integer.parseInt(request.getParameter("duracion")));
                ps.executeUpdate();
                ps.close();
                msgTexto = "Ruta registrada correctamente.";
                msgClase = "mensaje-exito";
                tabActiva = "tab-rutas";
            }

            /* ================= NUEVA AERONAVE ================= */
            else if ("aeronave".equals(accion)) {
                PreparedStatement ps = cn.prepareStatement(
                    "INSERT INTO aeronave (matricula, modelo, capacidad_total, estado_operativo) " +
                    "VALUES (?, ?, ?, ?)");
                ps.setString(1, request.getParameter("matricula").trim().toUpperCase());
                ps.setString(2, request.getParameter("modelo").trim());
                ps.setInt(3, Integer.parseInt(request.getParameter("capacidad")));
                ps.setString(4, request.getParameter("estado"));
                ps.executeUpdate();
                ps.close();
                msgTexto = "Aeronave registrada correctamente.";
                msgClase = "mensaje-exito";
                tabActiva = "tab-aviones";
            }

            /* ============ NUEVO HORARIO (con su día de operación) ============ */
            else if ("horario".equals(accion)) {
                /* Transacción: HORARIO y su fila HORARIO_DIA van juntos */
                cn.setAutoCommit(false);

                PreparedStatement psH = cn.prepareStatement(
                    "INSERT INTO horario (horario_id, ruta_id, hora_salida_std, hora_llegada_std, " +
                    "                     fecha_vigencia_desde, fecha_vigencia_hasta, estado) " +
                    "VALUES (seq_horario.NEXTVAL, ?, ?, ?, TO_DATE(?,'YYYY-MM-DD'), TO_DATE(?,'YYYY-MM-DD'), 'ACTIVO')");
                psH.setInt(1, Integer.parseInt(request.getParameter("ruta_id")));
                psH.setString(2, request.getParameter("hora_salida"));   // "HH:MM" del input time
                psH.setString(3, request.getParameter("hora_llegada"));
                psH.setString(4, request.getParameter("desde"));         // "YYYY-MM-DD" del input date
                psH.setString(5, request.getParameter("hasta"));
                psH.executeUpdate();
                psH.close();

                /* Día de operación en HORARIO_DIA (normalización 1FN) */
                PreparedStatement psD = cn.prepareStatement(
                    "INSERT INTO horario_dia (horario_dia_id, horario_id, dia_semana) " +
                    "VALUES (seq_horario_dia.NEXTVAL, seq_horario.CURRVAL, ?)");
                psD.setString(1, request.getParameter("dia"));
                psD.executeUpdate();
                psD.close();

                cn.commit();
                msgTexto = "Horario y día de operación registrados correctamente.";
                msgClase = "mensaje-exito";
                tabActiva = "tab-horarios";
            }

            /* ================= NUEVO VUELO ================= */
            else if ("vuelo".equals(accion)) {
                PreparedStatement ps = cn.prepareStatement(
                    "INSERT INTO vuelo (num_vuelo, horario_id, matricula, fecha_vuelo, hora_salida_real, estado_vuelo) " +
                    "VALUES (seq_vuelo.NEXTVAL, ?, ?, TO_DATE(?,'YYYY-MM-DD'), ?, ?)");
                ps.setInt(1, Integer.parseInt(request.getParameter("horario_id")));
                ps.setString(2, request.getParameter("matricula"));
                ps.setString(3, request.getParameter("fecha_vuelo"));
                String horaReal = request.getParameter("hora_real");
                ps.setString(4, (horaReal == null || horaReal.isEmpty()) ? null : horaReal);
                ps.setString(5, request.getParameter("estado_vuelo"));
                ps.executeUpdate();
                ps.close();

                /* Recuperar el número que la secuencia acaba de asignar */
                Statement st = cn.createStatement();
                ResultSet rv = st.executeQuery("SELECT seq_vuelo.CURRVAL FROM dual");
                rv.next();
                msgTexto = "Vuelo N° " + rv.getInt(1) + " registrado correctamente.";
                msgClase = "mensaje-exito";
                rv.close(); st.close();
                tabActiva = "tab-vuelos";
            }

        } catch (NumberFormatException e) {
            msgTexto = "Revisa los campos numéricos del formulario.";
            msgClase = "mensaje-error";
        } catch (SQLException e) {
            if (cn != null) try { cn.rollback(); } catch (SQLException ex) { }
            /* Traducir los errores más comunes de Oracle a mensajes claros:
               ORA-00001 UNIQUE, ORA-02290 CHECK, ORA-02291 FK inexistente,
               y el ORA-20002 del trigger trg_valida_aeronave (avión no ACTIVO) */
            int cod = e.getErrorCode();
            if      (cod == 1)     msgTexto = "Ya existe un registro con esa clave (dato duplicado).";
            else if (cod == 2290)  msgTexto = "Un valor no cumple las reglas de la tabla (revise estados/códigos).";
            else if (cod == 2291)  msgTexto = "La clave foránea no existe (verifique ruta/horario/matrícula).";
            else if (cod == 20002) msgTexto = "La aeronave no está ACTIVA: no puede asignarse al vuelo (regla del trigger).";
            else                   msgTexto = "Error de base de datos: " + e.getMessage();
            msgClase = "mensaje-error";
        } finally {
            if (cn != null) try { cn.setAutoCommit(true); cn.close(); } catch (SQLException e) { }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Cada página tiene su propio title -->
    <title>JAMMA Airlines — Rutas y Aviones</title>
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

        <section>
            <h2>Gestión de rutas y aviones</h2>
            <p style="color:var(--gris-texto); margin-bottom:16px;">
                Módulo para administradores de operaciones. Asigna rutas, aeronaves, horarios y vuelos.
            </p>

            <%-- Mensaje del resultado de la última acción --%>
            <% if (msgTexto != null) { %>
                <div class="<%= msgClase %>"><%= msgTexto %></div>
            <% } %>

            <!-- Pestañas -->
            <div class="tabs">
                <button class="tab <%= "tab-rutas".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-rutas', this)">Rutas</button>
                <button class="tab <%= "tab-aviones".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-aviones', this)">Aviones</button>
                <button class="tab <%= "tab-horarios".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-horarios', this)">Horarios</button>
                <button class="tab <%= "tab-vuelos".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-vuelos', this)">Vuelos</button>
            </div>

            <!-- ===== TAB: RUTAS ===== -->
            <div id="tab-rutas" class="tab-contenido <%= "tab-rutas".equals(tabActiva) ? "activo" : "" %>">

                <h3 style="margin-bottom:14px;">Asignar ruta</h3>

                <!-- Formulario — tabla RUTA; los aeropuertos vienen de la BD -->
                <form class="formulario" method="post" action="rutas-aviones.jsp">
                    <input type="hidden" name="accion" value="ruta">
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="origen">Aeropuerto de origen</label>
                            <select id="origen" name="origen" required>
                                <option value="">Seleccione...</option>
                                <%
                                    /* Cargar la lista real de aeropuertos una vez y
                                       reutilizarla en los dos <select> */
                                    StringBuilder opcAero = new StringBuilder();
                                    Connection cnA = null; Statement stA = null; ResultSet rsA = null;
                                    try {
                                        cnA = ConexionOracle.getConexion();
                                        stA = cnA.createStatement();
                                        rsA = stA.executeQuery(
                                            "SELECT codigo_iata, ciudad FROM aeropuerto ORDER BY codigo_iata");
                                        while (rsA.next()) {
                                            opcAero.append("<option value=\"")
                                                   .append(rsA.getString(1)).append("\">")
                                                   .append(rsA.getString(1)).append(" — ")
                                                   .append(rsA.getString(2)).append("</option>");
                                        }
                                    } catch (SQLException e) {
                                        opcAero.append("<option value=\"\">(Error al cargar)</option>");
                                    } finally {
                                        if (rsA != null) try { rsA.close(); } catch (SQLException e) { }
                                        if (stA != null) try { stA.close(); } catch (SQLException e) { }
                                        if (cnA != null) try { cnA.close(); } catch (SQLException e) { }
                                    }
                                    out.print(opcAero.toString());
                                %>
                            </select>
                        </div>
                        <div class="form-grupo">
                            <label for="destino">Aeropuerto de destino</label>
                            <select id="destino" name="destino" required>
                                <option value="">Seleccione...</option>
                                <%= opcAero.toString() %>
                            </select>
                        </div>
                    </div>
                    <div class="form-grupo">
                        <label for="duracion">Duración estimada (minutos)</label>
                        <input type="number" id="duracion" name="duracion"
                               placeholder="Ej: 90" min="10" required>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Guardar ruta</button>
                        <button type="reset"  class="btn btn-secundario" style="margin-left:10px;">Limpiar</button>
                    </div>
                </form>

                <!-- Tabla REAL de rutas -->
                <h3 style="margin-top:24px; margin-bottom:10px;">Rutas registradas</h3>
                <table id="tabla-rutas">
                    <thead>
                        <tr>
                            <th>ID Ruta</th>
                            <th>Origen</th>
                            <th>Destino</th>
                            <th>Duración (min)</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cn1 = null; Statement st1 = null; ResultSet rs1 = null;
                        try {
                            cn1 = ConexionOracle.getConexion();
                            st1 = cn1.createStatement();
                            rs1 = st1.executeQuery(
                                "SELECT r.ruta_id, r.cod_iata_origen || ' — ' || ao.ciudad AS origen, " +
                                "       r.cod_iata_destino || ' — ' || ad.ciudad AS destino, " +
                                "       r.duracion_estimada_min " +
                                "FROM ruta r " +
                                "JOIN aeropuerto ao ON ao.codigo_iata = r.cod_iata_origen " +
                                "JOIN aeropuerto ad ON ad.codigo_iata = r.cod_iata_destino " +
                                "ORDER BY r.ruta_id");
                            while (rs1.next()) {
                    %>
                        <tr>
                            <td><%= rs1.getInt(1) %></td>
                            <td><%= rs1.getString(2) %></td>
                            <td><%= rs1.getString(3) %></td>
                            <td><%= rs1.getInt(4) %></td>
                        </tr>
                    <%
                            }
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="4" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rs1 != null) try { rs1.close(); } catch (SQLException e) { }
                            if (st1 != null) try { st1.close(); } catch (SQLException e) { }
                            if (cn1 != null) try { cn1.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>

            </div>
            <!-- fin tab-rutas -->

            <!-- ===== TAB: AVIONES ===== -->
            <div id="tab-aviones" class="tab-contenido <%= "tab-aviones".equals(tabActiva) ? "activo" : "" %>">

                <h3 style="margin-bottom:14px;">Registrar aeronave</h3>

                <!-- Formulario — tabla AERONAVE -->
                <form class="formulario" method="post" action="rutas-aviones.jsp">
                    <input type="hidden" name="accion" value="aeronave">
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="matricula">Matrícula</label>
                            <input type="text" id="matricula" name="matricula"
                                   placeholder="Ej: HP-1804" maxlength="10" required>
                        </div>
                        <div class="form-grupo">
                            <label for="modelo">Modelo</label>
                            <input type="text" id="modelo" name="modelo"
                                   placeholder="Ej: Boeing 737-800" required>
                        </div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="capacidad">Capacidad total de pasajeros</label>
                            <input type="number" id="capacidad" name="capacidad"
                                   placeholder="Ej: 180" min="1" required>
                        </div>
                        <div class="form-grupo">
                            <label for="estado">Estado operativo</label>
                            <!-- Values del CHECK ck_aeronave_estado -->
                            <select id="estado" name="estado">
                                <option value="ACTIVO">Activo</option>
                                <option value="EN_MANTENIMIENTO">En mantenimiento</option>
                                <option value="RETIRADO">Retirado</option>
                            </select>
                        </div>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Registrar aeronave</button>
                        <button type="reset"  class="btn btn-secundario" style="margin-left:10px;">Limpiar</button>
                    </div>
                </form>

                <!-- Tabla REAL de aeronaves -->
                <h3 style="margin-top:24px; margin-bottom:10px;">Aeronaves registradas</h3>
                <table>
                    <thead>
                        <tr>
                            <th>Matrícula</th>
                            <th>Modelo</th>
                            <th>Capacidad</th>
                            <th>Estado</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cn2 = null; Statement st2 = null; ResultSet rs2 = null;
                        try {
                            cn2 = ConexionOracle.getConexion();
                            st2 = cn2.createStatement();
                            rs2 = st2.executeQuery(
                                "SELECT matricula, modelo, capacidad_total, estado_operativo " +
                                "FROM aeronave ORDER BY matricula");
                            while (rs2.next()) {
                    %>
                        <tr>
                            <td><%= rs2.getString(1) %></td>
                            <td><%= rs2.getString(2) %></td>
                            <td><%= rs2.getInt(3) %></td>
                            <td><%= rs2.getString(4) %></td>
                        </tr>
                    <%
                            }
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="4" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rs2 != null) try { rs2.close(); } catch (SQLException e) { }
                            if (st2 != null) try { st2.close(); } catch (SQLException e) { }
                            if (cn2 != null) try { cn2.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>

            </div>
            <!-- fin tab-aviones -->

            <!-- ===== TAB: HORARIOS ===== -->
            <div id="tab-horarios" class="tab-contenido <%= "tab-horarios".equals(tabActiva) ? "activo" : "" %>">

                <h3 style="margin-bottom:14px;">Registrar horario</h3>

                <!-- Formulario — tablas HORARIO y HORARIO_DIA -->
                <form class="formulario" method="post" action="rutas-aviones.jsp">
                    <input type="hidden" name="accion" value="horario">
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="ruta_id">Ruta</label>
                            <!-- Rutas reales desde la BD -->
                            <select id="ruta_id" name="ruta_id" required>
                                <option value="">Seleccione...</option>
                                <%
                                    Connection cnRt = null; Statement stRt = null; ResultSet rsRt = null;
                                    try {
                                        cnRt = ConexionOracle.getConexion();
                                        stRt = cnRt.createStatement();
                                        rsRt = stRt.executeQuery(
                                            "SELECT ruta_id, cod_iata_origen || ' → ' || cod_iata_destino AS r " +
                                            "FROM ruta ORDER BY ruta_id");
                                        while (rsRt.next()) {
                                %>
                                <option value="<%= rsRt.getInt(1) %>">Ruta <%= rsRt.getInt(1) %>: <%= rsRt.getString(2) %></option>
                                <%
                                        }
                                    } catch (SQLException e) { %>
                                <option value="">(Error al cargar)</option>
                                <%  } finally {
                                        if (rsRt != null) try { rsRt.close(); } catch (SQLException e) { }
                                        if (stRt != null) try { stRt.close(); } catch (SQLException e) { }
                                        if (cnRt != null) try { cnRt.close(); } catch (SQLException e) { }
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-grupo">
                            <label for="dia">Día de la semana</label>
                            <!-- Values del CHECK ck_hordia_dia -->
                            <select id="dia" name="dia">
                                <option value="LUN">Lunes</option>
                                <option value="MAR">Martes</option>
                                <option value="MIE">Miércoles</option>
                                <option value="JUE">Jueves</option>
                                <option value="VIE">Viernes</option>
                                <option value="SAB">Sábado</option>
                                <option value="DOM">Domingo</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="hora_salida">Hora de salida estándar</label>
                            <input type="time" id="hora_salida" name="hora_salida" required>
                        </div>
                        <div class="form-grupo">
                            <label for="hora_llegada">Hora de llegada estándar</label>
                            <input type="time" id="hora_llegada" name="hora_llegada" required>
                        </div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="desde">Vigencia desde</label>
                            <input type="date" id="desde" name="desde" required>
                        </div>
                        <div class="form-grupo">
                            <label for="hasta">Vigencia hasta</label>
                            <input type="date" id="hasta" name="hasta" required>
                        </div>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Guardar horario</button>
                        <button type="reset"  class="btn btn-secundario" style="margin-left:10px;">Limpiar</button>
                    </div>
                </form>

                <!-- Tabla REAL de horarios con sus días (LISTAGG los concatena) -->
                <h3 style="margin-top:24px; margin-bottom:10px;">Horarios registrados</h3>
                <table>
                    <thead>
                        <tr>
                            <th>ID Horario</th>
                            <th>Ruta</th>
                            <th>Días</th>
                            <th>Salida</th>
                            <th>Llegada</th>
                            <th>Vigencia</th>
                            <th>Estado</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cn3 = null; Statement st3 = null; ResultSet rs3 = null;
                        try {
                            cn3 = ConexionOracle.getConexion();
                            st3 = cn3.createStatement();
                            rs3 = st3.executeQuery(
                                "SELECT h.horario_id, r.cod_iata_origen || ' → ' || r.cod_iata_destino AS ruta, " +
                                "       NVL((SELECT LISTAGG(hd.dia_semana, ', ') WITHIN GROUP (ORDER BY hd.horario_dia_id) " +
                                "            FROM horario_dia hd WHERE hd.horario_id = h.horario_id), '—') AS dias, " +
                                "       h.hora_salida_std, h.hora_llegada_std, " +
                                "       TO_CHAR(h.fecha_vigencia_desde,'DD/MM/YY') || ' - ' || " +
                                "       TO_CHAR(h.fecha_vigencia_hasta,'DD/MM/YY') AS vigencia, h.estado " +
                                "FROM horario h JOIN ruta r ON r.ruta_id = h.ruta_id " +
                                "ORDER BY h.horario_id");
                            while (rs3.next()) {
                    %>
                        <tr>
                            <td><%= rs3.getInt(1) %></td>
                            <td><%= rs3.getString(2) %></td>
                            <td><%= rs3.getString(3) %></td>
                            <td><%= rs3.getString(4) %></td>
                            <td><%= rs3.getString(5) %></td>
                            <td><%= rs3.getString(6) %></td>
                            <td><%= rs3.getString(7) %></td>
                        </tr>
                    <%
                            }
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="7" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rs3 != null) try { rs3.close(); } catch (SQLException e) { }
                            if (st3 != null) try { st3.close(); } catch (SQLException e) { }
                            if (cn3 != null) try { cn3.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>

            </div>
            <!-- fin tab-horarios -->

            <!-- ===== TAB: VUELOS ===== -->
            <div id="tab-vuelos" class="tab-contenido <%= "tab-vuelos".equals(tabActiva) ? "activo" : "" %>">

                <h3 style="margin-bottom:14px;">Registrar vuelo</h3>
                <p style="color:var(--gris-texto); margin-bottom:12px; font-size:0.88em;">
                    El número de vuelo lo asigna automáticamente la secuencia
                    <code>seq_vuelo</code> de Oracle.
                </p>

                <!-- Formulario — tabla VUELO -->
                <form class="formulario" method="post" action="rutas-aviones.jsp">
                    <input type="hidden" name="accion" value="vuelo">
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="horario_id">Horario</label>
                            <select id="horario_id" name="horario_id" required>
                                <option value="">Seleccione...</option>
                                <%
                                    Connection cnH = null; Statement stH = null; ResultSet rsH = null;
                                    try {
                                        cnH = ConexionOracle.getConexion();
                                        stH = cnH.createStatement();
                                        rsH = stH.executeQuery(
                                            "SELECT h.horario_id, r.cod_iata_origen || '→' || r.cod_iata_destino " +
                                            "       || ' ' || h.hora_salida_std AS d " +
                                            "FROM horario h JOIN ruta r ON r.ruta_id = h.ruta_id " +
                                            "WHERE h.estado = 'ACTIVO' ORDER BY h.horario_id");
                                        while (rsH.next()) {
                                %>
                                <option value="<%= rsH.getInt(1) %>">Horario <%= rsH.getInt(1) %>: <%= rsH.getString(2) %></option>
                                <%
                                        }
                                    } catch (SQLException e) { %>
                                <option value="">(Error al cargar)</option>
                                <%  } finally {
                                        if (rsH != null) try { rsH.close(); } catch (SQLException e) { }
                                        if (stH != null) try { stH.close(); } catch (SQLException e) { }
                                        if (cnH != null) try { cnH.close(); } catch (SQLException e) { }
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-grupo">
                            <label for="matricula_v">Aeronave (solo activas)</label>
                            <select id="matricula_v" name="matricula" required>
                                <option value="">Seleccione...</option>
                                <%
                                    Connection cnAv = null; Statement stAv = null; ResultSet rsAv = null;
                                    try {
                                        cnAv = ConexionOracle.getConexion();
                                        stAv = cnAv.createStatement();
                                        /* El trigger trg_valida_aeronave rechaza aviones no
                                           ACTIVOS: filtramos desde el origen */
                                        rsAv = stAv.executeQuery(
                                            "SELECT matricula, modelo FROM aeronave " +
                                            "WHERE estado_operativo = 'ACTIVO' ORDER BY matricula");
                                        while (rsAv.next()) {
                                %>
                                <option value="<%= rsAv.getString(1) %>"><%= rsAv.getString(1) %> — <%= rsAv.getString(2) %></option>
                                <%
                                        }
                                    } catch (SQLException e) { %>
                                <option value="">(Error al cargar)</option>
                                <%  } finally {
                                        if (rsAv != null) try { rsAv.close(); } catch (SQLException e) { }
                                        if (stAv != null) try { stAv.close(); } catch (SQLException e) { }
                                        if (cnAv != null) try { cnAv.close(); } catch (SQLException e) { }
                                    }
                                %>
                            </select>
                        </div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="fecha_vuelo">Fecha del vuelo</label>
                            <input type="date" id="fecha_vuelo" name="fecha_vuelo" required>
                        </div>
                        <div class="form-grupo">
                            <label for="hora_real">Hora salida real (opcional)</label>
                            <input type="time" id="hora_real" name="hora_real">
                        </div>
                    </div>
                    <div class="form-grupo">
                        <label for="estado_vuelo">Estado del vuelo</label>
                        <!-- Values del CHECK ck_vuelo_estado -->
                        <select id="estado_vuelo" name="estado_vuelo">
                            <option value="PROGRAMADO">Programado</option>
                            <option value="EN_TIEMPO">En tiempo</option>
                            <option value="DEMORADO">Demorado</option>
                            <option value="ABORDANDO">Abordando</option>
                            <option value="CANCELADO">Cancelado</option>
                            <option value="COMPLETADO">Completado</option>
                        </select>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Guardar vuelo</button>
                        <button type="reset"  class="btn btn-secundario" style="margin-left:10px;">Limpiar</button>
                    </div>
                </form>

                <!-- Tabla REAL de vuelos -->
                <h3 style="margin-top:24px; margin-bottom:10px;">Vuelos registrados</h3>
                <table>
                    <thead>
                        <tr>
                            <th>N° Vuelo</th>
                            <th>Ruta</th>
                            <th>Aeronave</th>
                            <th>Fecha</th>
                            <th>Salida std</th>
                            <th>Estado</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cn4 = null; Statement st4 = null; ResultSet rs4 = null;
                        try {
                            cn4 = ConexionOracle.getConexion();
                            st4 = cn4.createStatement();
                            rs4 = st4.executeQuery(
                                "SELECT v.num_vuelo, r.cod_iata_origen || ' → ' || r.cod_iata_destino AS ruta, " +
                                "       v.matricula, TO_CHAR(v.fecha_vuelo,'YYYY-MM-DD') AS f, " +
                                "       h.hora_salida_std, v.estado_vuelo " +
                                "FROM vuelo v " +
                                "JOIN horario h ON h.horario_id = v.horario_id " +
                                "JOIN ruta r    ON r.ruta_id = h.ruta_id " +
                                "ORDER BY v.num_vuelo");
                            while (rs4.next()) {
                    %>
                        <tr>
                            <td><%= rs4.getInt(1) %></td>
                            <td><%= rs4.getString(2) %></td>
                            <td><%= rs4.getString(3) %></td>
                            <td><%= rs4.getString(4) %></td>
                            <td><%= rs4.getString(5) %></td>
                            <td><%= rs4.getString(6) %></td>
                        </tr>
                    <%
                            }
                        } catch (SQLException e) {
                    %>
                        <tr><td colspan="6" class="mensaje-error"><%= e.getMessage() %></td></tr>
                    <%
                        } finally {
                            if (rs4 != null) try { rs4.close(); } catch (SQLException e) { }
                            if (st4 != null) try { st4.close(); } catch (SQLException e) { }
                            if (cn4 != null) try { cn4.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>

            </div>
            <!-- fin tab-vuelos -->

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
