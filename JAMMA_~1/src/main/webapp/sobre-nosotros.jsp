<%-- ========================================================================
     sobre-nosotros.jsp — Presentación del equipo
     JAMMA Airlines — Proyecto Final Programación de Software II
     Grupo 4: Velásquez, Roca, Barría, Rojas, Gálvez
     Universidad Tecnológica de Panamá — 2025
     ------------------------------------------------------------------------
     Página informativa (no requiere BD). Se convirtió a JSP para:
       - Mostrar el usuario con sesión iniciada en el encabezado.
       - Adaptar el menú (Iniciar sesión / Salir) según la sesión.
       - Que el "Cerrar sesión" del footer invalide la sesión real
         (logout.jsp) y regrese al login, como piden las pautas.
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    /* Página pública: puede verse sin sesión, pero si hay sesión
       se muestra el usuario y la opción "Salir". */
    String usuarioSesion = (String) session.getAttribute("usuario");
    String rolSesion     = (String) session.getAttribute("rol");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Cada página tiene su propio title -->
    <title>JAMMA Airlines — Sobre Nosotros</title>
    <link rel="stylesheet" href="css/estilos.css">

    <style>
        /* Tarjetas de integrantes */
        .equipo-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 20px;
            margin-top: 16px;
        }

        .integrante-card {
            background: #fff;
            border: 1px solid var(--gris-borde);
            border-radius: 8px;
            padding: 20px;
            display: flex;
            flex-direction: column;
            gap: 10px;
        }

        /* Avatar con iniciales */
        .avatar {
            width: 70px;
            height: 70px;
            border-radius: 50%;
            background-color: var(--azul-medio);
            color: #fff;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: Georgia, serif;
            font-size: 1.4em;
            font-weight: bold;
            margin-bottom: 6px;
        }

        .integrante-nombre {
            font-family: Georgia, serif;
            font-size: 1.05em;
            color: var(--azul-oscuro);
            font-weight: bold;
        }

        .integrante-dato {
            font-size: 0.83em;
            color: var(--gris-texto);
            font-family: 'Trebuchet MS', Tahoma, sans-serif;
        }

        .integrante-dato span {
            font-weight: bold;
            color: var(--azul-medio);
        }

        .integrante-experiencia {
            font-size: 0.83em;
            color: var(--gris-texto);
            font-family: 'Trebuchet MS', Tahoma, sans-serif;
            border-top: 1px solid var(--gris-borde);
            padding-top: 10px;
            margin-top: 4px;
            line-height: 1.5;
        }
    </style>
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
            <h2>Nuestro equipo — Grupo N° 4</h2>
            <p style="color:var(--gris-texto); margin-bottom:4px;">
                Estudiantes de Ingeniería de Sistemas — Universidad Tecnológica de Panamá<br>
                Asignatura: Programación de Software II &nbsp;|&nbsp; Facilitador: Paulo Picota
            </p>
        </section>

        <section>
            <h2>Integrantes</h2>

            <!--
                Cada integrante lleva: nombre, cédula (placeholder),
                carrera y resumen de experiencia como desarrollador.
            -->
            <div class="equipo-grid">

                <!-- Integrante 1 -->
<div class="integrante-card">
    <img src="img/joe.jpeg" alt="Jonathan Velásquez"
         style="width:70px; height:70px; border-radius:50%; object-fit:cover;">
    <div class="integrante-nombre">Jonathan Velasquez</div>
    <div class="integrante-dato"><span>Cedula:</span> 8-1022-292</div>
    <div class="integrante-dato"><span>Carrera:</span> Ingeniería de Software</div>
    <div class="integrante-experiencia">
        Interés en sistemas web y bases de datos relacionales.
        Ha trabajado con Java, HTML y CSS en proyectos universitarios.
        En este proyecto se encargo del módulo de usuarios (cliente, administrador).
    </div>
</div>

<!-- Integrante 2 -->
<div class="integrante-card">
    <img src="img/maria.jpeg" alt="María Roca"
         style="width:70px; height:70px; border-radius:50%; object-fit:cover;">
    <div class="integrante-nombre">Maria Roca</div>
    <div class="integrante-dato"><span>Cedula:</span> 8-1029-1351</div>
    <div class="integrante-dato"><span>Carrera:</span> Ingeniería de Software</div>
    <div class="integrante-experiencia">
        Estudiante con habilidades en diseño de interfaces y HTML/CSS.
        Participo en el desarrollo del frontend general, incluyendo la
        estructura de navegacion y los estilos del sitio.
    </div>
</div>

<!-- Integrante 3 -->
<div class="integrante-card">
    <img src="img/michelle.jpeg" alt="Ana Barría"
         style="width:70px; height:70px; border-radius:50%; object-fit:cover;">
    <div class="integrante-nombre">Ana Barria</div>
    <div class="integrante-dato"><span>Cedula:</span> 7-715-243</div>
    <div class="integrante-dato"><span>Carrera:</span> Ingeniería de Software</div>
    <div class="integrante-experiencia">
        Enfocada en el módulo de registro de usuarios y validaciones de
        formularios. Tiene experiencia en programacion orientada a objetos
        con Java y conocimientos básicos de JSP.
    </div>
</div>

<!-- Integrante 4 -->
<div class="integrante-card">
    <img src="img/miky.jpeg" alt="Miguel Rojas"
         style="width:70px; height:70px; border-radius:50%; object-fit:cover;">
    <div class="integrante-nombre">Miguel Rojas</div>
    <div class="integrante-dato"><span>Cedula:</span> E-8-212418</div>
    <div class="integrante-dato"><span>Carrera:</span> Ingeniería de Software</div>
    <div class="integrante-experiencia">
        Responsable del modulo de reservas de vuelos (seleccion de asiento,
        clase, horarios). Ha trabajado con Oracle y SQL en la asignatura
        de Base de Datos.
    </div>
</div>

<!-- Integrante 5 -->
<div class="integrante-card">
    <img src="img/muso.jpeg" alt="Moises Gálvez"
         style="width:70px; height:70px; border-radius:50%; object-fit:cover;">
    <div class="integrante-nombre">Moises Galvez</div>
    <div class="integrante-dato"><span>Cedula:</span> 8-1024-1285</div>
    <div class="integrante-dato"><span>Carrera:</span> Ingeniería de Software</div>
    <div class="integrante-experiencia">
        Encargado del modulo de asignacion de rutas, aviones y del panel
        de reportes. Tiene experiencia en consultas SQL y en
        la integración de backend con presentacion web.
    </div>
</div>
            <!-- fin equipo-grid -->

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
