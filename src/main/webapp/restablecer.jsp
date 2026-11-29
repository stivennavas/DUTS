<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*,java.security.*" %>
<%@ include file="conexion.jsp" %>
<%@ include file="seguridad.jsp" %>
<%
    String token=request.getParameter("token"), msg="";
    boolean ok=false;
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        token=request.getParameter("token");
        String clave=request.getParameter("contrasena");
        if (clave==null || clave.length()<8)msg="La contraseña debe tener al menos 8 caracteres.";
        else try (Connection cn=conectarBD()) {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes("UTF-8"));
                StringBuilder sb = new StringBuilder();
                for (byte bt : digest) sb.append(String.format("%02x", bt));
                String hash = sb.toString();
            cn.setAutoCommit(false);
            int uid=-1;
            try (PreparedStatement ps=cn.prepareStatement("SELECT usuario_id FROM recuperacion_tokens WHERE token_hash=? AND usado=0 AND vence_en>NOW() FOR UPDATE")) {
                ps.setString(1, hash);
                try (ResultSet rs=ps.executeQuery()) {
                    if (rs.next())uid=rs.getInt(1);
                }
            }

            if (uid>0) {
                try (PreparedStatement ps=cn.prepareStatement("UPDATE usuarios SET contrasena_hash=? WHERE id=?")) {
                    ps.setString(1, crearHash(clave));
                    ps.setInt(2, uid);
                    ps.executeUpdate();
                }

                try (PreparedStatement ps=cn.prepareStatement("UPDATE recuperacion_tokens SET usado=1 WHERE token_hash=?")) {
                    ps.setString(1, hash);
                    ps.executeUpdate();
                }

                cn.commit();
                ok=true;
                msg="Contraseña actualizada. Ya puedes ingresar.";
            } else {
                cn.rollback();
                msg="El enlace no es válido o ya venció.";
            }
        } catch (Exception e) {
            msg="No se pudo actualizar la contraseña.";
        }
    }
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Nueva contraseña</title>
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
            <div class="card mx-auto" style="max-width:520px">
                <div class="card-body">
                    <h3>Nueva contraseña</h3>
                    <% if (!msg.isEmpty()) { %>
                        <div class="alert <%=ok?"alert-success":"alert-warning"%> "><%=msg%></div>
                    <% } %>
                    <% if (!ok) { %>
                        <form method="post">
                            <input type="hidden" name="token" value="<%=token==null?"":token%> ">
                            <label class="form-label">Contraseña nueva</label>
                            <input type="password" name="contrasena" minlength="8" class="form-control mb-3" required>
                            <button class="btn btn-primary">Guardar contraseña</button>
                        </form>
                    <% } else { %>
                        <a href="login.jsp">Ir al ingreso</a>
                    <% } %>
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
