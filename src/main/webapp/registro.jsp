<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*" %>
<%@ include file="conexion.jsp" %>
<%@ include file="seguridad.jsp" %>
<%
    String mensaje="";
    boolean ok=false;
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String doc=request.getParameter("documento"), nom=request.getParameter("nombres"),
                ape=request.getParameter("apellidos"), correo=request.getParameter("correo"),
                clave=request.getParameter("contrasena"), programa=request.getParameter("programa"),
                semestre=request.getParameter("semestre");
        if (clave==null || clave.length()<8) {
            mensaje="La contraseña debe tener mínimo 8 caracteres.";
        } else {
            Connection cn=null;
            try {
                cn=conectarBD();
                cn.setAutoCommit(false);
                int id;
                try (PreparedStatement ps=cn.prepareStatement("INSERT INTO usuarios(documento,nombres,apellidos,correo,contrasena_hash,programa,semestre) VALUES(?,?,?,?,?,?,?)",
                        Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, doc);
                    ps.setString(2, nom);
                    ps.setString(3, ape);
                    ps.setString(4, correo);
                    ps.setString(5, crearHash(clave));
                    ps.setString(6, programa);
                    ps.setInt(7, Integer.parseInt(semestre));
                    ps.executeUpdate();
                    try (ResultSet rs=ps.getGeneratedKeys()) {
                        rs.next();
                        id=rs.getInt(1);
                    }
                }

                try (PreparedStatement ps=cn.prepareStatement("INSERT INTO billeteras(usuario_id) VALUES(?)")) {
                    ps.setInt(1, id);
                    ps.executeUpdate();
                }

                cn.commit();
                ok=true;
                mensaje="Cuenta creada. Ya puedes iniciar sesión.";
            } catch (Exception e) {
                if (cn!=null)cn.rollback();
                mensaje="No se pudo registrar. Verifica que el documento y correo no estén registrados.";
            } finally {
                if (cn!=null)cn.close();
            }
        }
    }
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Registro DUTS</title>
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
        <div class="container py-4">
            <div class="row justify-content-center">
                <div class="col-lg-6">
                    <div class="card">
                        <div class="card-body p-4">
                            <h3>Registro de estudiante</h3>
                            <% if (!mensaje.isEmpty()) { %>
                                <div class="alert <%=ok?"alert-success":"alert-warning"%> "><%=mensaje%></div>
                            <% } %>
                            <form method="post">
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Documento</label>
                                        <input name="documento" class="form-control" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Nombres</label>
                                        <input name="nombres" class="form-control" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Apellidos</label>
                                        <input name="apellidos" class="form-control" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Correo</label>
                                        <input name="correo" type="email" class="form-control" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Programa académico</label>
                                        <input name="programa" class="form-control" maxlength="120"
                                                placeholder="Ej. Tecnología en Desarrollo de Sistemas Informáticos" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Semestre</label>
                                        <select name="semestre" class="form-select" required>
                                            <option value="">Selecciona tu semestre</option>
                                            <% for (int i=1; i<=10; i++) { %>
                                                <option value="<%=i%>"><%=i%></option>
                                            <% } %>
                                        </select>
                                    </div>
                                    <div class="col-12 mb-3">
                                        <label class="form-label">Contraseña (mínimo 8 caracteres)</label>
                                        <input name="contrasena" type="password" minlength="8" class="form-control"
                                                required>
                                    </div>
                                </div>
                                <button class="btn btn-primary">Registrarme</button>
                                <a href="login.jsp" class="btn btn-link">Volver</a>
                            </form>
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
