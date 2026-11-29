<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*,java.security.*,java.util.*" %>
<%@ include file="conexion.jsp" %>
<%
    String msg="", link="";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String correo=request.getParameter("correo");
        try (Connection cn=conectarBD();
                PreparedStatement ps=cn.prepareStatement("SELECT id FROM usuarios WHERE correo=? AND estado='ACTIVO'")) {
            ps.setString(1, correo);
            try (ResultSet rs=ps.executeQuery()) {
                if (rs.next()) {
                    byte[] b=new byte[32];
                    new SecureRandom().nextBytes(b);
                    String token=Base64.getUrlEncoder().withoutPadding().encodeToString(b);
                     byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes("UTF-8"));
                        StringBuilder sb = new StringBuilder();
                        for (byte bt : digest) sb.append(String.format("%02x", bt));
                        String hash = sb.toString();
                    try (PreparedStatement ins=cn.prepareStatement("INSERT INTO recuperacion_tokens(usuario_id,token_hash,vence_en) VALUES(?,?,DATE_ADD(NOW(),INTERVAL 30 MINUTE))")) {
                        ins.setInt(1, rs.getInt(1));
                        ins.setString(2, hash);
                        ins.executeUpdate();
                    }

                    link="restablecer.jsp?token=" + token;
                }
            }

            msg="Si el correo está registrado, se generó un enlace de recuperación válido por 30 minutos.";
        } catch (Exception e) {
            msg="No se pudo procesar la solicitud.";
        }
    }
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Recuperar contraseña</title>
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
                    <h3>Recuperar contraseña</h3>
                    <p>Escribe el correo asociado a tu cuenta.</p>
                    <% if (!msg.isEmpty()) { %>
                        <div class="alert alert-info"><%=msg%></div>
                    <% } %>
                    <form method="post">
                        <input class="form-control mb-3" type="email" name="correo" required placeholder="Correo">
                        <button class="btn btn-primary">Generar enlace</button>
                    </form>
                    <% if (!link.isEmpty()) { %>
                        <div class="alert alert-warning mt-3">
                            Modo prototipo: el envío de correo aún no está configurado. Enlace de prueba:
                            <a href="<%=link%> ">Restablecer contraseña</a>
                        </div>
                    <% } %>
                    <a href="login.jsp">Volver al ingreso</a>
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
