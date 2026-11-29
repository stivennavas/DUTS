<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%@ include file="seguridad.jsp" %>
<%
    String error="";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String correo=request.getParameter("correo"), clave=request.getParameter("contrasena");
        try (Connection cn=conectarBD();
                PreparedStatement ps=cn.prepareStatement("SELECT id,nombres,apellidos,contrasena_hash,rol FROM usuarios WHERE correo=? AND estado='ACTIVO'")) {
            ps.setString(1, correo);
            try (ResultSet rs=ps.executeQuery()) {
                if (rs.next() && verificarClave(clave, rs.getString("contrasena_hash"))) {
                    session.setAttribute("usuarioId", rs.getInt("id"));
                    session.setAttribute("nombres", rs.getString("nombres"));
                    session.setAttribute("apellidos", rs.getString("apellidos"));
                    session.setAttribute("rol", rs.getString("rol"));
                    session.setMaxInactiveInterval(20*60);
                    response.sendRedirect("ADMINISTRADOR".equals(rs.getString("rol")) ? "administrador.jsp" : "estudiante.jsp");
                    return;
                } else error="Correo o contraseña incorrectos.";
            }
        } catch (Exception e) {
            error="No fue posible iniciar sesión. Verifica la base de datos.";
        }
    }
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Ingreso DUTS</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            :root {
                --bs-primary: #c5d600;
                --bs-primary-rgb: 197,214,0;
            }

            .btn-primary {
                --bs-btn-bg: #c5d600;
                --bs-btn-border-color: #c5d600;
                --bs-btn-hover-bg: #aebf00;
                --bs-btn-hover-border-color: #aebf00;
                --bs-btn-active-bg: #9eae00;
                --bs-btn-active-border-color: #9eae00;
                --bs-btn-color: #252525;
                --bs-btn-hover-color: #252525;
            }

            .btn-outline-primary {
                --bs-btn-color: #829000;
                --bs-btn-border-color: #aabd00;
                --bs-btn-hover-bg: #c5d600;
                --bs-btn-hover-border-color: #c5d600;
                --bs-btn-hover-color: #252525;
            }

            .bg-primary, .navbar.bg-primary {
                background-color: #c5d600 !important;
            }

            .navbar.bg-primary .navbar-brand, .navbar.bg-primary .navbar-text {
                color: #252525 !important;
            }

            .text-primary {
                color: #899600 !important;
            }

            .progress-bar {
                background-color: #c5d600 !important;
                color: #252525;
            }

            .uts-header {
                background: #fff;
                border-bottom: 4px solid #c5d600;
                padding: 10px 0;
            }

            .uts-header img {
                display: block;
                width: min(100%, 220px);
                height: auto;
            }

            .uts-footer {
                background: #c5d600;
                color: #252525;
                margin-top: auto;
                padding: 18px 12px;
                text-align: center;
                font-size: .9rem;
                width: 100%;
            }

            .uts-footer strong {
                font-weight: 700;
            }

            body {
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            .container.py-4, .container.py-5 {
                flex: 1 0 auto;
            }

            @media (max-width:576px) {
                .uts-header img {
                    width: min(100%, 180px);
                }
            }
        </style>
        <link rel="stylesheet" href="css/uts-watermark.css">
    </head>
    <body class="bg-light">
        <header class="uts-header">
            <div class="container">
                <a href="index.jsp" aria-label="Inicio DUTS - UTS">
                    <img src="img/uts.png" alt="Universitaria Tecnológica de Santander - Lo hacemos posible">
                </a>
            </div>
        </header>
        <div class="container py-5">
            <div class="row justify-content-center">
                <div class="col-md-5">
                    <div class="card shadow-sm">
                        <div class="card-body p-4">
                            <h2 class="text-primary text-center">DUTS</h2>
                            <p class="text-center text-muted">Plataforma estudiantil UTS</p>
                            <% if (!error.isEmpty()) { %>
                                <div class="alert alert-danger"><%=error%></div>
                            <% } %>
                            <form method="post">
                                <div class="mb-3">
                                    <label class="form-label">Correo institucional</label>
                                    <input class="form-control" type="email" name="correo" required>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Contraseña</label>
                                    <input class="form-control" type="password" name="contrasena" required>
                                </div>
                                <button class="btn btn-primary w-100">Ingresar</button>
                            </form>
                            <div class="d-flex justify-content-between mt-3">
                                <a href="registro.jsp">Crear cuenta</a>
                                <a href="recuperar.jsp">¿Olvidaste tu contraseña?</a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <footer class="uts-footer">
            <div class="container">
                <strong>DUTS · Plataforma estudiantil UTS</strong><br> Universitaria Tecnológica de Santander · ¡Lo hacemos posible!
            </div>
        </footer>
    </body>
</html>
