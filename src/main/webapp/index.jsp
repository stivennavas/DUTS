<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("usuarioId") == null) {
        response.sendRedirect("login.jsp");
    } else if ("ADMINISTRADOR".equals(session.getAttribute("rol"))) {
        response.sendRedirect("administrador.jsp");
    } else {
        response.sendRedirect("estudiante.jsp");
    }
%>
