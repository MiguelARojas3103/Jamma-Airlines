<%-- ========================================================================
     reservas.jsp — Gestión de reservas
     Vista diferenciada por rol:
       CLIENTE         → tabla de vuelos disponibles + sus reservas
       AGENTE/ADMIN    → formulario completo + todas las reservas + modificar
     JAMMA Airlines — Proyecto Final Programación de Software II
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, modelo.ConexionOracle" %>
<%
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");
    if (usuarioSesion == null) {
        response.sendRedirect("login.jsp?error=2");
        return;
    }

    Integer pasajeroSesion = (Integer) session.getAttribute("pasajero_id");
    boolean esCliente  = "CLIENTE".equals(rolSesion);
    boolean esAgente   = "AGENTE".equals(rolSesion);
    boolean esAdminOpe = "ADMIN_OPERACIONES".equals(rolSesion);
    boolean esAdminGen = "ADMIN_GENERAL".equals(rolSesion);
    boolean esStaff    = esAgente || esAdminOpe || esAdminGen;

    String msgTexto  = null;
    String msgClase  = null;
    String tabActiva = "tab-nueva";
    String buscarId  = request.getParameter("buscar_id");

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        Connection cn = null;
        try {
            cn = ConexionOracle.getConexion();

            if ("crear".equals(accion)) {
                int    numVuelo   = Integer.parseInt(request.getParameter("num_vuelo"));
                int    pasajeroId = esCliente && pasajeroSesion != null
                                    ? pasajeroSesion
                                    : Integer.parseInt(request.getParameter("pasajero_id"));
                String clase   = request.getParameter("clase");
                String asiento = request.getParameter("asiento").trim().toUpperCase();

                CallableStatement cs = cn.prepareCall("{call p_crear_reserva(?,?,?,?)}");
                cs.setInt(1, pasajeroId); cs.setInt(2, numVuelo);
                cs.setString(3, clase);   cs.setString(4, asiento);
                cs.execute(); cs.close();

                PreparedStatement ps = cn.prepareStatement(
                    "SELECT reserva_id, precio_pagado FROM reserva " +
                    "WHERE num_vuelo=? AND asiento_asignado=? AND pasajero_id=? AND estado_reserva='CONFIRMADA'");
                ps.setInt(1, numVuelo); ps.setString(2, asiento); ps.setInt(3, pasajeroId);
                ResultSet rv = ps.executeQuery();
                if (rv.next()) {
                    msgTexto = "Reserva N° " + rv.getInt(1) + " creada. Vuelo " + numVuelo +
                               ", asiento " + asiento + ", precio: $" + rv.getBigDecimal(2) + ".";
                    msgClase = "mensaje-exito";
                } else {
                    msgTexto = "No se pudo crear la reserva: asiento ocupado, sin cupo o sin tarifa vigente.";
                    msgClase = "mensaje-error";
                }
                rv.close(); ps.close();
                tabActiva = "tab-mis-reservas";
            }
            else if ("checkin".equals(accion)) {
                int idRes = Integer.parseInt(request.getParameter("reserva_id"));
                CallableStatement cs = cn.prepareCall("{call p_realizar_checkin(?)}");
                cs.setInt(1, idRes); cs.execute(); cs.close();
                PreparedStatement ps = cn.prepareStatement(
                    "SELECT estado_checkin, num_tarjeta_embarque FROM reserva WHERE reserva_id=?");
                ps.setInt(1, idRes);
                ResultSet rv = ps.executeQuery();
                if (rv.next() && "REALIZADO".equals(rv.getString(1))) {
                    msgTexto = "Check-in de la reserva " + idRes + " realizado. Tarjeta: " + rv.getString(2);
                    msgClase = "mensaje-exito";
                } else {
                    msgTexto = "No se pudo hacer el check-in de la reserva " + idRes + ".";
                    msgClase = "mensaje-error";
                }
                rv.close(); ps.close();
                tabActiva = "tab-mis-reservas";
            }
            else if ("cancelar".equals(accion)) {
                int idRes = Integer.parseInt(request.getParameter("reserva_id"));
                CallableStatement cs = cn.prepareCall("{call p_cancelar_reserva(?)}");
                cs.setInt(1, idRes); cs.execute(); cs.close();
                PreparedStatement ps = cn.prepareStatement(
                    "SELECT estado_reserva FROM reserva WHERE reserva_id=?");
                ps.setInt(1, idRes);
                ResultSet rv = ps.executeQuery();
                if (rv.next() && "CANCELADA".equals(rv.getString(1))) {
                    msgTexto = "Reserva " + idRes + " cancelada correctamente.";
                    msgClase = "mensaje-exito";
                } else {
                    msgTexto = "No se pudo cancelar la reserva " + idRes + ".";
                    msgClase = "mensaje-error";
                }
                rv.close(); ps.close();
                tabActiva = "tab-mis-reservas";
            }
            else if ("modificar".equals(accion) && esStaff) {
                int    idRes   = Integer.parseInt(request.getParameter("reserva_id"));
                String asiento = request.getParameter("nuevo_asiento").trim().toUpperCase();
                PreparedStatement ps = cn.prepareStatement(
                    "UPDATE reserva SET asiento_asignado=? WHERE reserva_id=? AND estado_reserva<>'CANCELADA'");
                ps.setString(1, asiento); ps.setInt(2, idRes);
                int filas = ps.executeUpdate();
                cn.commit(); ps.close();
                if (filas > 0) {
                    msgTexto = "Reserva " + idRes + " actualizada: nuevo asiento " + asiento + ".";
                    msgClase = "mensaje-exito";
                } else {
                    msgTexto = "No se modifico: la reserva no existe o esta cancelada.";
                    msgClase = "mensaje-error";
                }
                tabActiva = "tab-modificar";
                buscarId  = String.valueOf(idRes);
            }
        } catch (NumberFormatException e) {
            msgTexto = "Revisa los campos numericos."; msgClase = "mensaje-error";
        } catch (SQLException e) {
            if (e.getErrorCode() == 1) { msgTexto = "Ese asiento ya esta ocupado."; tabActiva = "tab-modificar"; }
            else { msgTexto = "Error de base de datos: " + e.getMessage(); }
            msgClase = "mensaje-error";
        } finally {
            if (cn != null) try { cn.close(); } catch (SQLException e) { }
        }
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JAMMA Airlines — Reservas</title>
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
            <span class="usuario-sesion"><%= usuarioSesion %> · <%= rolSesion %></span>
        </div>
    </header>
    <%
        String rolNav     = (String) session.getAttribute("rol");
        boolean esClienteNav  = "CLIENTE".equals(rolNav);
        boolean esAgenteNav   = "AGENTE".equals(rolNav);
        boolean esAdminOpeNav = "ADMIN_OPERACIONES".equals(rolNav);
        boolean esAdminGenNav = "ADMIN_GENERAL".equals(rolNav);
    %>
    <nav><ul>
        <li><a href="index.jsp">Home</a></li>
        <%-- Registro solo visible para admins, no para clientes ya registrados --%>
<% if (esAdminGenNav || esAdminOpeNav || esAgenteNav) { %>
    <li><a href="registro-usuario.jsp">Registro</a></li>
<% } %>
        <li><a href="reservas.jsp" class="activo">Reservas</a></li>
        <% if (esAdminOpeNav || esAdminGenNav) { %><li><a href="rutas-aviones.jsp">Rutas y Aviones</a></li><% } %>
        <% if (esAdminOpeNav || esAdminGenNav) { %><li><a href="reportes.jsp">Reportes</a></li><% } %>
        <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %><li><a href="historial-pasajeros.jsp">Historial</a></li><% } %>
        <li><a href="sobre-nosotros.jsp">Sobre Nosotros</a></li>
        <li><a href="logout.jsp">Salir</a></li>
    </ul></nav>

    <main>
        <% if (msgTexto != null) { %>
            <div class="<%= msgClase %>" style="margin-bottom:16px;"><%= msgTexto %></div>
        <% } %>

        <%-- ===== VISTA CLIENTE ===== --%>
        <% if (esCliente) { %>

        <section>
            <h2>Vuelos disponibles</h2>
            <p style="color:var(--texto-suave); margin-bottom:16px;">
                Selecciona un vuelo y haz clic en Reservar para elegir tu asiento y clase.
            </p>
            <table>
                <thead>
                    <tr>
                        <th>N° Vuelo</th><th>Origen</th><th>Destino</th>
                        <th>Fecha</th><th>Salida</th><th>Llegada est.</th>
                        <th>Estado</th><th>Accion</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection cnVD = null; Statement stVD = null; ResultSet rsVD = null;
                    try {
                        cnVD = ConexionOracle.getConexion();
                        stVD = cnVD.createStatement();
                        rsVD = stVD.executeQuery(
                            "SELECT num_vuelo, origen, ciudad_origen, destino, ciudad_destino, " +
                            "TO_CHAR(fecha_vuelo,'DD/MM/YYYY') AS fecha, hora_salida_std, hora_llegada_std, estado_vuelo " +
                            "FROM v_vuelos_disponibles ORDER BY fecha_vuelo, num_vuelo");
                        boolean hayV = false;
                        while (rsVD.next()) {
                            hayV = true;
                %>
                    <tr>
                        <td><%= rsVD.getInt("num_vuelo") %></td>
                        <td><%= rsVD.getString("origen") %> — <%= rsVD.getString("ciudad_origen") %></td>
                        <td><%= rsVD.getString("destino") %> — <%= rsVD.getString("ciudad_destino") %></td>
                        <td><%= rsVD.getString("fecha") %></td>
                        <td><%= rsVD.getString("hora_salida_std") %></td>
                        <td><%= rsVD.getString("hora_llegada_std") %></td>
                        <td><%= rsVD.getString("estado_vuelo") %></td>
                        <td>
                            <button class="btn btn-primario"
                                    onclick="seleccionarVuelo('<%= rsVD.getInt("num_vuelo") %>')">
                                Reservar
                            </button>
                        </td>
                    </tr>
                <%
                        }
                        if (!hayV) {
                %><tr><td colspan="8" style="text-align:center;color:var(--texto-suave);">No hay vuelos disponibles en este momento.</td></tr><%
                        }
                    } catch (SQLException e) {
                %><tr><td colspan="8" class="mensaje-error">Error al cargar vuelos: <%= e.getMessage() %></td></tr><%
                    } finally {
                        if (rsVD != null) try { rsVD.close(); } catch (SQLException e) { }
                        if (stVD != null) try { stVD.close(); } catch (SQLException e) { }
                        if (cnVD != null) try { cnVD.close(); } catch (SQLException e) { }
                    }
                %>
                </tbody>
            </table>
        </section>

        <section id="form-reserva-cliente" style="display:none;">
            <h2>Confirmar reserva</h2>
            <form class="formulario" method="post" action="reservas.jsp">
                <input type="hidden" name="accion" value="crear">
                <div class="form-fila">
                    <div class="form-grupo">
                        <label>Vuelo seleccionado</label>
                        <input type="text" id="vuelo-display" readonly>
                        <input type="hidden" id="num_vuelo_c" name="num_vuelo">
                    </div>
                    <div class="form-grupo">
                        <label for="clase_c">Clase</label>
                        <select id="clase_c" name="clase" required>
                            <option value="">Seleccione clase...</option>
                            <option value="ECONOMICA">Economica</option>
                            <option value="EJECUTIVA">Ejecutiva</option>
                            <option value="PRIMERA">Primera clase</option>
                        </select>
                    </div>
                </div>
                <div class="form-grupo">
                    <label for="asiento_c">Asiento</label>
                    <input type="text" id="asiento_c" name="asiento" placeholder="Ej: 14A" maxlength="4" required>
                </div>
                <div class="mt-16">
                    <button type="submit" class="btn btn-primario">Confirmar reserva</button>
                    <button type="button" class="btn btn-secundario" style="margin-left:10px;"
                            onclick="document.getElementById('form-reserva-cliente').style.display='none';">
                        Cancelar
                    </button>
                </div>
            </form>
        </section>

        <section>
            <h2>Mis reservas</h2>
            <table>
                <thead>
                    <tr>
                        <th>N° Reserva</th><th>Vuelo</th><th>Clase</th><th>Asiento</th>
                        <th>Fecha</th><th>Precio</th><th>Estado</th><th>Check-in</th><th>Acciones</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    Connection cnRC = null; PreparedStatement psRC = null; ResultSet rsRC = null;
                    try {
                        cnRC = ConexionOracle.getConexion();
                        psRC = cnRC.prepareStatement(
                            "SELECT r.reserva_id, r.num_vuelo, r.clase, r.asiento_asignado, " +
                            "TO_CHAR(r.fecha_reserva,'YYYY-MM-DD') AS fecha, " +
                            "r.precio_pagado, r.estado_reserva, r.estado_checkin " +
                            "FROM reserva r WHERE r.pasajero_id=? ORDER BY r.reserva_id DESC");
                        psRC.setInt(1, pasajeroSesion != null ? pasajeroSesion : 0);
                        rsRC = psRC.executeQuery();
                        boolean hayC = false;
                        while (rsRC.next()) {
                            hayC = true;
                            int idR    = rsRC.getInt("reserva_id");
                            String est = rsRC.getString("estado_reserva");
                            String chk = rsRC.getString("estado_checkin");
                %>
                    <tr>
                        <td><%= idR %></td>
                        <td><%= rsRC.getInt("num_vuelo") %></td>
                        <td><%= rsRC.getString("clase") %></td>
                        <td><%= rsRC.getString("asiento_asignado") %></td>
                        <td><%= rsRC.getString("fecha") %></td>
                        <td>$<%= rsRC.getBigDecimal("precio_pagado") %></td>
                        <td><%= est %></td>
                        <td><%= chk %></td>
                        <td>
                            <% if ("CONFIRMADA".equals(est) && "PENDIENTE".equals(chk)) { %>
                            <form method="post" action="reservas.jsp" style="display:inline;">
                                <input type="hidden" name="accion" value="checkin">
                                <input type="hidden" name="reserva_id" value="<%= idR %>">
                                <button type="submit" class="btn btn-primario">Check-in</button>
                            </form>
                            <% } %>
                            <% if (!"CANCELADA".equals(est)) { %>
                            <form method="post" action="reservas.jsp" style="display:inline;"
                                  onsubmit="return confirmarEliminar('Cancelar la reserva <%= idR %>?');">
                                <input type="hidden" name="accion" value="cancelar">
                                <input type="hidden" name="reserva_id" value="<%= idR %>">
                                <button type="submit" class="btn btn-secundario">Cancelar</button>
                            </form>
                            <% } %>
                        </td>
                    </tr>
                <%
                        }
                        if (!hayC) {
                %><tr><td colspan="9" style="text-align:center;color:var(--texto-suave);">No tienes reservas registradas aun.</td></tr><%
                        }
                    } catch (SQLException e) {
                %><tr><td colspan="9" class="mensaje-error"><%= e.getMessage() %></td></tr><%
                    } finally {
                        if (rsRC != null) try { rsRC.close(); } catch (SQLException e) { }
                        if (psRC != null) try { psRC.close(); } catch (SQLException e) { }
                        if (cnRC != null) try { cnRC.close(); } catch (SQLException e) { }
                    }
                %>
                </tbody>
            </table>
        </section>

        <%-- ===== VISTA STAFF ===== --%>
        <% } else if (esStaff) { %>

        <section>
            <h2>Gestion de reservas</h2>
            <div class="tabs">
                <button class="tab <%= "tab-nueva".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-nueva',this)">Nueva reserva</button>
                <button class="tab <%= "tab-mis-reservas".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-mis-reservas',this)">Todas las reservas</button>
                <button class="tab <%= "tab-modificar".equals(tabActiva) ? "activo" : "" %>"
                        onclick="cambiarTab('tab-modificar',this)">Modificar reserva</button>
            </div>

            <div id="tab-nueva" class="tab-contenido <%= "tab-nueva".equals(tabActiva) ? "activo" : "" %>">
                <form class="formulario" method="post" action="reservas.jsp">
                    <input type="hidden" name="accion" value="crear">
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="num_vuelo">Vuelo disponible</label>
                            <select id="num_vuelo" name="num_vuelo" required>
                                <option value="">Seleccione un vuelo...</option>
                                <%
                                    Connection cnV = null; Statement stV = null; ResultSet rsV = null;
                                    try {
                                        cnV = ConexionOracle.getConexion();
                                        stV = cnV.createStatement();
                                        rsV = stV.executeQuery(
                                            "SELECT num_vuelo, origen, destino, " +
                                            "TO_CHAR(fecha_vuelo,'DD/MM/YYYY') AS f, hora_salida_std " +
                                            "FROM v_vuelos_disponibles ORDER BY fecha_vuelo, num_vuelo");
                                        while (rsV.next()) {
                                %><option value="<%= rsV.getInt("num_vuelo") %>">
                                    Vuelo <%= rsV.getInt("num_vuelo") %> — <%= rsV.getString("origen") %> a
                                    <%= rsV.getString("destino") %> — <%= rsV.getString("f") %>
                                    <%= rsV.getString("hora_salida_std") %>
                                </option><%
                                        }
                                    } catch (SQLException e) {
                                %><option value="">(Error: <%= e.getMessage() %>)</option><%
                                    } finally {
                                        if (rsV != null) try { rsV.close(); } catch (SQLException e) { }
                                        if (stV != null) try { stV.close(); } catch (SQLException e) { }
                                        if (cnV != null) try { cnV.close(); } catch (SQLException e) { }
                                    }
                                %>
                            </select>
                        </div>
                        <div class="form-grupo">
                            <label for="pasajero_id">ID del pasajero</label>
                            <input type="number" id="pasajero_id" name="pasajero_id" placeholder="Ej: 1" required>
                        </div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo">
                            <label for="clase">Clase</label>
                            <select id="clase" name="clase" required>
                                <option value="">Seleccione clase...</option>
                                <option value="ECONOMICA">Economica</option>
                                <option value="EJECUTIVA">Ejecutiva</option>
                                <option value="PRIMERA">Primera clase</option>
                            </select>
                        </div>
                        <div class="form-grupo">
                            <label for="asiento">Asiento</label>
                            <input type="text" id="asiento" name="asiento" placeholder="Ej: 14A" maxlength="4" required>
                        </div>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Confirmar reserva</button>
                        <button type="reset" class="btn btn-secundario" style="margin-left:10px;">Limpiar</button>
                    </div>
                </form>
            </div>

            <div id="tab-mis-reservas" class="tab-contenido <%= "tab-mis-reservas".equals(tabActiva) ? "activo" : "" %>">
                <div style="margin-bottom:12px;">
                    <input type="text" placeholder="Buscar..." onkeyup="filtrarTabla('br','tr')" id="br"
                           style="padding:8px 12px;border:1px solid var(--borde);border-radius:4px;font-size:0.9em;width:300px;">
                </div>
                <table id="tr">
                    <thead>
                        <tr><th>N° Reserva</th><th>Pasajero</th><th>Vuelo</th><th>Clase</th>
                            <th>Asiento</th><th>Fecha</th><th>Precio</th><th>Estado</th><th>Check-in</th><th>Acciones</th></tr>
                    </thead>
                    <tbody>
                    <%
                        Connection cnR = null; PreparedStatement psR = null; ResultSet rsR = null;
                        try {
                            cnR = ConexionOracle.getConexion();
                            psR = cnR.prepareStatement(
                                "SELECT r.reserva_id, p.nombre||' '||p.apellidos AS pasajero, " +
                                "r.num_vuelo, r.clase, r.asiento_asignado, " +
                                "TO_CHAR(r.fecha_reserva,'YYYY-MM-DD') AS fecha, " +
                                "r.precio_pagado, r.estado_reserva, r.estado_checkin " +
                                "FROM reserva r JOIN pasajero p ON p.pasajero_id=r.pasajero_id ORDER BY r.reserva_id DESC");
                            rsR = psR.executeQuery();
                            boolean hay = false;
                            while (rsR.next()) {
                                hay = true;
                                int idR    = rsR.getInt("reserva_id");
                                String est = rsR.getString("estado_reserva");
                                String chk = rsR.getString("estado_checkin");
                    %>
                        <tr>
                            <td><%= idR %></td><td><%= rsR.getString("pasajero") %></td>
                            <td><%= rsR.getInt("num_vuelo") %></td><td><%= rsR.getString("clase") %></td>
                            <td><%= rsR.getString("asiento_asignado") %></td><td><%= rsR.getString("fecha") %></td>
                            <td>$<%= rsR.getBigDecimal("precio_pagado") %></td>
                            <td><%= est %></td><td><%= chk %></td>
                            <td>
                                <% if ("CONFIRMADA".equals(est) && "PENDIENTE".equals(chk)) { %>
                                <form method="post" action="reservas.jsp" style="display:inline;">
                                    <input type="hidden" name="accion" value="checkin">
                                    <input type="hidden" name="reserva_id" value="<%= idR %>">
                                    <button type="submit" class="btn btn-primario">Check-in</button>
                                </form>
                                <% } %>
                                <% if (!"CANCELADA".equals(est)) { %>
                                <form method="post" action="reservas.jsp" style="display:inline;"
                                      onsubmit="return confirmarEliminar('Cancelar reserva <%= idR %>?');">
                                    <input type="hidden" name="accion" value="cancelar">
                                    <input type="hidden" name="reserva_id" value="<%= idR %>">
                                    <button type="submit" class="btn btn-secundario">Cancelar</button>
                                </form>
                                <% } %>
                            </td>
                        </tr>
                    <%
                            }
                            if (!hay) {
                    %><tr><td colspan="10" style="text-align:center;color:var(--texto-suave);">No hay reservas registradas.</td></tr><%
                            }
                        } catch (SQLException e) {
                    %><tr><td colspan="10" class="mensaje-error"><%= e.getMessage() %></td></tr><%
                        } finally {
                            if (rsR != null) try { rsR.close(); } catch (SQLException e) { }
                            if (psR != null) try { psR.close(); } catch (SQLException e) { }
                            if (cnR != null) try { cnR.close(); } catch (SQLException e) { }
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <div id="tab-modificar" class="tab-contenido <%= "tab-modificar".equals(tabActiva) ? "activo" : "" %>">
                <p style="color:var(--texto-suave); margin-bottom:16px;">
                    Busca una reserva por numero y modifica el asiento asignado.
                </p>
                <form class="formulario" method="get" action="reservas.jsp"
                      style="display:flex;gap:10px;align-items:flex-end;margin-bottom:20px;">
                    <div class="form-grupo" style="margin:0;flex:1;">
                        <label for="buscar_id">Numero de reserva</label>
                        <input type="number" id="buscar_id" name="buscar_id"
                               value="<%= buscarId != null ? buscarId : "" %>" placeholder="Ej: 1">
                    </div>
                    <button type="submit" class="btn btn-primario">Buscar</button>
                </form>
                <%
                    if (buscarId != null && !buscarId.trim().isEmpty()) {
                        Connection cnB = null; PreparedStatement psB = null; ResultSet rsB = null;
                        try {
                            cnB = ConexionOracle.getConexion();
                            psB = cnB.prepareStatement(
                                "SELECT r.reserva_id, r.num_vuelo, r.clase, r.asiento_asignado, " +
                                "r.estado_reserva, p.nombre||' '||p.apellidos AS pasajero " +
                                "FROM reserva r JOIN pasajero p ON p.pasajero_id=r.pasajero_id WHERE r.reserva_id=?");
                            psB.setInt(1, Integer.parseInt(buscarId.trim()));
                            rsB = psB.executeQuery();
                            if (rsB.next()) {
                %>
                <h3>Datos de la reserva</h3>
                <form class="formulario" method="post" action="reservas.jsp">
                    <input type="hidden" name="accion" value="modificar">
                    <input type="hidden" name="reserva_id" value="<%= rsB.getInt("reserva_id") %>">
                    <div class="form-fila">
                        <div class="form-grupo"><label>N° de reserva</label>
                            <input type="text" value="<%= rsB.getInt("reserva_id") %>" readonly></div>
                        <div class="form-grupo"><label>Pasajero</label>
                            <input type="text" value="<%= rsB.getString("pasajero") %>" readonly></div>
                    </div>
                    <div class="form-fila">
                        <div class="form-grupo"><label>Vuelo / Clase / Estado</label>
                            <input type="text" readonly
                                   value="Vuelo <%= rsB.getInt("num_vuelo") %> — <%= rsB.getString("clase") %> — <%= rsB.getString("estado_reserva") %>"></div>
                        <div class="form-grupo"><label for="nuevo_asiento">Nuevo asiento</label>
                            <input type="text" id="nuevo_asiento" name="nuevo_asiento"
                                   value="<%= rsB.getString("asiento_asignado") %>" maxlength="4" required></div>
                    </div>
                    <div class="mt-16">
                        <button type="submit" class="btn btn-primario">Guardar cambios</button>
                    </div>
                </form>
                <%
                            } else {
                %><div class="mensaje-error">No existe una reserva con el numero <%= buscarId %>.</div><%
                            }
                        } catch (NumberFormatException e) {
                %><div class="mensaje-error">El numero de reserva debe ser numerico.</div><%
                        } catch (SQLException e) {
                %><div class="mensaje-error">Error: <%= e.getMessage() %></div><%
                        } finally {
                            if (rsB != null) try { rsB.close(); } catch (SQLException e) { }
                            if (psB != null) try { psB.close(); } catch (SQLException e) { }
                            if (cnB != null) try { cnB.close(); } catch (SQLException e) { }
                        }
                    }
                %>
            </div>
        </section>

        <% } %>

        <%-- Boton WhatsApp solo CLIENTE --%>
        <% if (esCliente) { %>
        <section style="border-top-color:#1abcb8;text-align:center;padding:24px;">
            <h3>Necesitas ayuda con tu reserva?</h3>
            <p style="color:var(--texto-suave);margin:8px 0 16px;">
                Comunicate con un agente de atencion al cliente.
            </p>
            <a href="https://wa.me/50769762725" target="_blank" class="btn btn-primario"
               style="background-color:#25d366;font-size:1em;padding:12px 28px;">
                Contactar agente por WhatsApp
            </a>
            <p style="margin-top:10px;font-size:0.82em;color:var(--texto-suave);">
                Tambien puedes llamar al +507 6976-2725
            </p>
        </section>
        <% } %>

    </main>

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
    <script>
        function seleccionarVuelo(numVuelo) {
            document.getElementById('num_vuelo_c').value = numVuelo;
            document.getElementById('vuelo-display').value = 'Vuelo ' + numVuelo;
            document.getElementById('form-reserva-cliente').style.display = 'block';
            document.getElementById('form-reserva-cliente').scrollIntoView({behavior:'smooth'});
        }
    </script>
</body>
</html>
