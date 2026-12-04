<%-- ========================================================================
     login.jsp — Página de inicio de sesión
     JAMMA Airlines — Proyecto Final Programación de Software II
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String error = request.getParameter("error");
    String salir = request.getParameter("salir");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>JAMMA Airlines — Iniciar Sesion</title>
    <link rel="stylesheet" href="css/estilos.css">
    <style>
        /* Fondo exclusivo de la pantalla de login */
        body {
            background: linear-gradient(160deg, #1e2d6b 45%, #16245a);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        .login-contenedor {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 40px 16px;
        }

        .login-caja {
            background-color: #ffffff;
            border-radius: 6px;
            padding: 40px 36px;
            width: 100%;
            max-width: 380px;
            border-top: 4px solid #1abcb8;
        }

        .login-titulo {
            text-align: center;
            margin-bottom: 28px;
        }

        .login-titulo .icono-logo {
            width: 56px;
            height: 56px;
            background-color: #1abcb8;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: Georgia, serif;
            font-weight: bold;
            font-size: 1.2em;
            color: #1e2d6b;
            margin: 0 auto 14px;
        }

        .login-titulo h1 {
            font-size: 1.3em;
            color: #1e2d6b;
            margin-bottom: 4px;
        }

        .login-titulo p {
            font-size: 0.82em;
            color: #7a8a9a;
        }
    </style>
</head>
<body>

    <!-- ===== HEADER — solo logo y busqueda, sin menu (pagina de login) ===== -->
    <header>
        <div class="header-logo">
            <img src="img/logo.png" alt="JAMMA Airlines" 
     			style="height:48px; width:48px; border-radius:50%; object-fit:cover;">
            <div>
                <div class="nombre-aerolinea">JAMMA Airlines</div>
                <div class="slogan">Hub de las Americas · Panama</div>
            </div>
        </div>
        <!-- Iconos requeridos por las instrucciones del proyecto -->
        <div class="header-iconos">
            <a href="https://www.google.com" target="_blank">Buscar</a>
        </div>
    </header>

    <!-- ===== FORMULARIO DE LOGIN ===== -->
    <div class="login-contenedor">
        <div class="login-caja">

            <div class="login-titulo">
                <img src="img/logo.png" alt="JAMMA Airlines" 
     			style="height:48px; width:48px; border-radius:50%; object-fit:cover;">
                <h1>Iniciar sesion</h1>
                <p>Ingresa tus credenciales para continuar</p>
            </div>

            <%-- Mensajes de resultado enviados por validar-login.jsp o logout.jsp --%>
            <% if ("1".equals(error)) { %>
                <div class="mensaje-error">Usuario o contrasena incorrectos.</div>
            <% } else if ("2".equals(error)) { %>
                <div class="mensaje-error">Debes iniciar sesion para acceder a esa pagina.</div>
            <% } else if ("1".equals(salir)) { %>
                <div class="mensaje-exito">Sesion cerrada. Hasta pronto.</div>
            <% } %>

            <!-- POST a validar-login.jsp — procesa contra Oracle -->
            <form action="validar-login.jsp" method="post" class="formulario">

                <div class="form-grupo">
                    <label for="usuario">Usuario</label>
                    <input type="text" id="usuario" name="usuario"
                           placeholder="Ej: cliente01" autocomplete="username" required>
                </div>

                <div class="form-grupo">
                    <label for="clave">Contrasena</label>
                    <input type="password" id="clave" name="clave"
                           placeholder="••••••••" autocomplete="current-password" required>
                </div>

                <div class="mt-16">
                    <button type="submit" class="btn btn-primario btn-bloque">
                        Entrar
                    </button>
                </div>

            </form>

            <p style="text-align:center; margin-top:14px; font-size:0.8em; color:#8a9bb5;">
                No tienes cuenta? <a href="registro-usuario.jsp"
                style="color:#13918e; text-decoration:none; font-weight:bold;">Registrate aqui</a>.
            </p>

        </div>
    </div>

    <!-- ===== FOOTER reducido — solo Home y Sobre Nosotros en login ===== -->
    <footer>
        <div class="footer-interno">
            <nav class="footer-nav">
                <a href="index.jsp">Home</a>
                <a href="sobre-nosotros.jsp">Sobre Nosotros</a>
            </nav>
            <p class="footer-copyright">2025 JAMMA Airlines. Todos los derechos reservados.</p>
        </div>
    </footer>

    <script src="js/scripts.js"></script>
</body>
</html>
