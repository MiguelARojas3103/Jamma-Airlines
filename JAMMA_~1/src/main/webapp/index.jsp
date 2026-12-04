<%-- ========================================================================
     index.jsp — Pagina principal (Home)
     JAMMA Airlines — Proyecto Final Programación de Software II
     Muestra noticias: 2 articulos + 1 video con enlace a la fuente.
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    /* Leer datos de sesion para mostrar saludo personalizado */
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JAMMA Airlines — Home</title>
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
                <div class="slogan">Hub de las Americas · Panama</div>
            </div>
        </div>
        <div class="header-iconos">
            <!-- Icono de busqueda enlaza a Google.com segun instrucciones del proyecto -->
            <a href="https://www.google.com" target="_blank">Buscar</a>
            <% if (usuarioSesion != null) { %>
                <span class="usuario-sesion"><%= usuarioSesion %> · <%= rolSesion %></span>
            <% } %>
        </div>
    </header>

    <!-- ===== MENU DE NAVEGACION ===== -->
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

        <!-- Seccion hero de bienvenida -->
        <div class="hero">
            <h1>Bienvenido a JAMMA Airlines</h1>
            <% if (usuarioSesion != null) { %>
                <p>Hola, <%= usuarioSesion %>. Gestiona vuelos, reservas y operaciones desde aqui.</p>
            <% } else { %>
                <p>Sistema de gestion de vuelos, reservas y pasajeros — Panama</p>
            <% } %>
        </div>

        <!-- Ultimas noticias: 2 articulos + 1 video (requerido por el proyecto) -->
        <section>
            <h2>Ultimas noticias de aviacion</h2>

            <div class="tarjetas-grid">

                <%-- Noticia 1: Articulo --%>
				<div class="tarjeta">
   					 <img src="img/noticia1.jpeg" alt="Copa Airlines Starlink" 
    				 style="width:100%; height:140px; object-fit:cover;">
    			<div class="tarjeta-cuerpo">
        			<h3>Copa Airlines ofrece internet Starlink en sus aviones</h3>
        			<p>Copa Airlines se convierte en la primera aerolinea de Latinoamerica
           			en incorporar la tecnologia Starlink para ofrecer internet de alta
           			velocidad a bordo de sus vuelos.</p>
        			<!-- Enlace a la pagina fuente de la noticia -->
        			<a href="https://informeaereo.com/aerolineas/copa-airlines-redefine-la-conectividad-a-bordo-en-latinoamerica-con-la-incoporacion-de-starlink/"
           				target="_blank">Leer articulo completo</a>
    			</div>
			</div>

                <%-- Noticia 2: Articulo --%>
                <div class="tarjeta">
                    <img src="img/noticia2.jpeg" alt="Retrasos" 
    				 style="width:100%; height:140px; object-fit:cover;">
                    <div class="tarjeta-cuerpo">
                        <h3>¿Qué pasa en los aeropuertos hoy? Hay retrasos y cancelaciones de vuelos</h3>
                        <p>Cientos de vuelos fueron retrasados o cancelados en los principales
           					aeropuertos de Estados Unidos debido a condiciones climaticas adversas
           					y alta demanda de viajeros.</p>
                        <!-- Enlace a la pagina fuente de la noticia -->
                        <a href=" https://www.univision.com/noticias/estados-unidos/que-pasa-en-los-aeropuertos-hoy-martes-17-de-marzo-2026-hay-retrasos-y-cancelaciones-de-vuelos"
                           target="_blank">Leer articulo completo</a>
                    </div>
                </div>

                <%-- Noticia 3: Video --%>
				<div class="tarjeta">
    				<div style="position:relative; padding-bottom:56.25%; height:0; overflow:hidden;">
        			<iframe
            			src="https://www.youtube.com/embed/EkZa8aDa-yw"
            			title="Aeropuerto de Tocumen niega filtracion de datos"
            			style="position:absolute; top:0; left:0; width:100%; height:100%; border:none;"
            			allowfullscreen>
        			</iframe>
    			</div>
    			<div class="tarjeta-cuerpo">
        			<h3>Aeropuerto de Tocumen niega supuesta filtracion de datos</h3>
        			<p>El Aeropuerto Internacional de Tocumen emitio un comunicado oficial
           				desmintiendo reportes sobre una supuesta filtracion de datos de
           				sus sistemas internos.</p>
        			<!-- Enlace a la pagina fuente del video -->
        			<a href="https://www.youtube.com/watch?v=EkZa8aDa-yw"
           				target="_blank">Ver en YouTube</a>
    			</div>
			</div>

            </div>
        </section>

 <!-- Acceso rapido filtrado por rol -->
        <section>
            <h2>Acceso rapido</h2>
            <div style="display:flex; gap:12px; flex-wrap:wrap; margin-top:8px;">
                <%-- Reservas: todos los roles --%>
                <a href="reservas.jsp" class="btn btn-primario">Nueva reserva</a>

                <%-- Rutas y aviones: solo Admin Operaciones y Admin General --%>
                <% if (esAdminOpeNav || esAdminGenNav) { %>
                    <a href="rutas-aviones.jsp" class="btn btn-secundario">Rutas y aviones</a>
                <% } %>

                <%-- Reportes: solo Admin Operaciones y Admin General --%>
                <% if (esAdminOpeNav || esAdminGenNav) { %>
                    <a href="reportes.jsp" class="btn btn-primario">Ver reportes</a>
                <% } %>

                <%-- Historial: Agente, Admin Operaciones y Admin General --%>
                <% if (esAgenteNav || esAdminOpeNav || esAdminGenNav) { %>
                    <a href="historial-pasajeros.jsp" class="btn btn-secundario">Historial pasajeros</a>
                <% } %>
            </div>
        </section>

    </main>

    <!-- ===== FOOTER filtrado por rol ===== -->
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
