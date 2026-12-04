<%-- ========================================================================
     logout.jsp — Cierre de sesión
     JAMMA Airlines — Proyecto Final Programación de Software II
     ------------------------------------------------------------------------
     Invalida la sesión HTTP en el servidor (se borran usuario, rol, etc.)
     y regresa a la página de login, tal como lo piden las instrucciones:
     "La opción de logout nos lleva de vuelta a la página de login".
     ======================================================================== --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    /* Eliminar todos los atributos y destruir la sesión actual */
    session.invalidate();

    /* Volver al login mostrando el mensaje de despedida */
    response.sendRedirect("login.jsp?salir=1");
%>
