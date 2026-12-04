<%-- ========================================================================
     validar-login.jsp — Procesa el inicio de sesión contra Oracle
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     1. Recibe usuario y clave por POST desde login.jsp.
     2. Calcula el SHA-256 de la clave (Seguridad.sha256).
     3. Busca en USUARIO_SISTEMA un usuario ACTIVO con ese hash usando
        PreparedStatement (evita inyección SQL).
     4. Si existe → guarda usuario, rol y pasajero_id en la sesión HTTP
        y redirige al Home. Si no → vuelve al login con ?error=1.
     Esta página no muestra HTML: solo procesa y redirige.
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
         import="java.sql.*, modelo.ConexionOracle, modelo.Seguridad" %>
<%
    /* Asegurar que los datos del formulario lleguen bien en UTF-8 */
    request.setCharacterEncoding("UTF-8");

    String usuario = request.getParameter("usuario");
    String clave   = request.getParameter("clave");

    /* Validación básica en el servidor (además del required del HTML) */
    if (usuario == null || clave == null ||
        usuario.trim().isEmpty() || clave.trim().isEmpty()) {
        response.sendRedirect("login.jsp?error=1");
        return;
    }

    /* Hash SHA-256 de la contraseña escrita, para comparar con la BD */
    String hashClave = Seguridad.sha256(clave.trim());

    Connection cn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        cn = ConexionOracle.getConexion();

        /* Consulta parametrizada: ? evita concatenar texto del usuario */
        String sql =
            "SELECT u.usuario_id, u.rol, u.pasajero_id, " +
            "       NVL(p.nombre || ' ' || p.apellidos, u.username) AS nombre_mostrar " +
            "FROM   usuario_sistema u " +
            "LEFT JOIN pasajero p ON p.pasajero_id = u.pasajero_id " +
            "WHERE  u.username = ? AND u.password_hash = ? AND u.estado = 'ACTIVO'";

        ps = cn.prepareStatement(sql);
        ps.setString(1, usuario.trim());
        ps.setString(2, hashClave);
        rs = ps.executeQuery();

        if (rs.next()) {
            /* Credenciales correctas: registrar la sesión del usuario */
            session.setAttribute("usuario",     usuario.trim());
            session.setAttribute("rol",         rs.getString("rol"));
            session.setAttribute("usuario_id",  rs.getInt("usuario_id"));
            /* pasajero_id puede ser NULL (agentes/administradores) */
            int pid = rs.getInt("pasajero_id");
            session.setAttribute("pasajero_id", rs.wasNull() ? null : Integer.valueOf(pid));

            response.sendRedirect("index.jsp");
        } else {
            /* No coincide usuario+hash o el usuario está INACTIVO */
            response.sendRedirect("login.jsp?error=1");
        }
    } catch (SQLException e) {
        /* Problema de conexión o de consulta: se informa en el login */
        response.sendRedirect("login.jsp?error=1");
    } finally {
        /* Cerrar siempre los recursos JDBC, en orden inverso de apertura */
        if (rs != null) try { rs.close(); } catch (SQLException e) { }
        if (ps != null) try { ps.close(); } catch (SQLException e) { }
        if (cn != null) try { cn.close(); } catch (SQLException e) { }
    }
%>
