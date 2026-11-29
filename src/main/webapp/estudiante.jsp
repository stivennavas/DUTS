<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*,java.math.*" %>
<%@ include file="conexion.jsp" %>
<%
    Integer usuarioId = (Integer) session.getAttribute("usuarioId");
    if (usuarioId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!"ESTUDIANTE".equals(session.getAttribute("rol"))) {
        response.sendError(403);
        return;
    }

    String vista = request.getParameter("vista");
    if (vista == null) vista = "inicio";
    String nombre = String.valueOf(session.getAttribute("nombres"));
    BigDecimal saldo = BigDecimal.ZERO, acumulado = BigDecimal.ZERO;
    try (Connection cn = conectarBD();
            PreparedStatement ps = cn.prepareStatement( "SELECT saldo_disponible,total_acumulado FROM billeteras WHERE usuario_id=?")) {
        ps.setInt(1, usuarioId);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                saldo = rs.getBigDecimal(1);
                acumulado = rs.getBigDecimal(2);
            }
        }
    }

    BigDecimal metaGraduacion = new BigDecimal("70000");
    BigDecimal faltan = metaGraduacion.subtract(acumulado);
    boolean metaCumplida = acumulado.compareTo(metaGraduacion) >= 0;
    if (faltan.signum() < 0) faltan = BigDecimal.ZERO;
    double progreso = Math.max(0, Math.min(100, acumulado.doubleValue() / 70000.0 * 100));
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>DUTS - Estudiante</title>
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
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="estudiante.jsp">DUTS</a>
                <span class="navbar-text text-white">Hola, <%= nombre %></span>
                <a class="btn btn-outline-dark btn-sm" href="cerrarSesion.jsp">Cerrar sesión</a>
            </div>
        </nav>
        <div class="container py-4">
            <div class="row">
                <aside class="col-lg-3 mb-3">
                    <div class="list-group">
                        <a class="list-group-item" href="estudiante.jsp?vista=inicio">Dashboard</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=eventos">Eventos UTS</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=movimientos">Movimientos y promedios</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=perfil">Mi perfil</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=notificaciones">Notificaciones</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=ranking">Ranking e insignias</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=calendario">Calendario académico</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=evaluaciones">Evaluar eventos</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=soporte">Soporte</a>
                        <a class="list-group-item" href="estudiante.jsp?vista=noticias">Noticias</a>
                        <a class="list-group-item" href="galeria.jsp">Galería UTS</a>
                    </div>
                </aside>
                <main class="col-lg-9">
                    <%
                        String aviso=(String)session.getAttribute("mensajeDuts");
                        if (aviso!=null) {
                            session.removeAttribute("mensajeDuts");
                    %>
                        <div class="alert alert-info"><%=aviso%></div>
                    <% } %>
                    <% if ("inicio".equals(vista)) { %>
                        <h3>Dashboard estudiantil</h3>
                        <div class="row g-3 my-2">
                            <div class="col-md-4">
                                <div class="card card-body">
                                    <small>Saldo disponible</small>
                                    <h3><%= saldo %> DUTS</h3>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="card card-body">
                                    <small>Total acumulado</small>
                                    <h3><%= acumulado %> DUTS</h3>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="card card-body">
                                    <small>Meta de graduación</small>
                                    <h3><%= String.format("%.1f", progreso) %>%</h3>
                                </div>
                            </div>
                        </div>
                        <div class="card card-body">
                            <div class="progress" role="progressbar">
                                <div class="progress-bar" style="width:<%= progreso %>%">
                                    <%= String.format("%.1f", progreso) %>%
                                </div>
                            </div>
                            <% if (metaCumplida) { %>
                                <p class="mt-2 mb-0 text-success">
                                    <strong>¡Meta de graduación cumplida!</strong> Tu total acumulado actual es de <%= acumulado %> DUTS.
                                </p>
                            <% } else { %>
                                <p class="mt-2 mb-0">Te faltan <b><%= faltan %> DUTS</b> para llegar a 70.000.</p>
                            <% } %>
                        </div>
                        <h5 class="mt-4">Accesos rápidos</h5>
                        <div class="d-flex flex-wrap gap-2">
                            <a class="btn btn-primary" href="estudiante.jsp?vista=eventos">Inscribirme a eventos</a>
                            <a class="btn btn-outline-primary" href="estudiante.jsp?vista=movimientos">Ver movimientos</a>
                            <a class="btn btn-outline-primary" href="estudiante.jsp?vista=calendario">Ver calendario</a>
                        </div>
                    <% } else if ("eventos".equals(vista)) { %>
                        <h3>Eventos UTS</h3>
                        <form class="row g-2 mb-3" method="get">
                            <input type="hidden" name="vista" value="eventos">
                            <div class="col-md-8">
                                <input class="form-control" name="buscar" placeholder="Buscar por nombre o categoría"
                                        value="<%= request.getParameter("buscar") == null ? "" : request.getParameter("buscar") %>">
                            </div>
                            <div class="col-md-4">
                                <button class="btn btn-primary">Buscar</button>
                            </div>
                        </form>
                        <div class="table-responsive">
                            <table class="table table-striped bg-white">
                                <thead>
                                    <tr>
                                        <th>Evento</th>
                                        <th>Fecha</th>
                                        <th>Categoría</th>
                                        <th>Recompensa</th>
                                        <th>Acción</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        try (Connection cn = conectarBD();
                                                PreparedStatement ps = cn.prepareStatement( "SELECT e.*, (SELECT COUNT(*) FROM inscripciones i WHERE i.evento_id=e.id AND i.estado IN ('INSCRITO','ASISTIO')) inscritos "
                                                + "FROM eventos e WHERE e.estado='PUBLICADO' AND e.fecha_inicio>=NOW() AND (e.titulo LIKE ? OR e.categoria LIKE ?) ORDER BY e.fecha_inicio")) {
                                            String buscar = request.getParameter("buscar");
                                            if (buscar == null) buscar = "";
                                            ps.setString(1, "%" + buscar + "%");
                                            ps.setString(2, "%" + buscar + "%");
                                            try (ResultSet rs = ps.executeQuery()) {
                                                while (rs.next()) {
                                    %>
                                                <tr>
                                                    <td>
                                                        <% if (rs.getString("imagen_url")!=null && !rs.getString("imagen_url").isEmpty()) { %>
                                                            <img src="<%=rs.getString("imagen_url")%>"
                                                                    alt="Imagen del evento"
                                                                    style="width:76px;height:76px;object-fit:cover;border-radius:8px"
                                                                    class="mb-1">
                                                            <br>
                                                        <% } %>
                                                        <b><%= rs.getString("titulo") %></b><br><small><%= rs.getString("descripcion") == null ? "" : rs.getString("descripcion") %></small>
                                                    </td>
                                                    <td><%= rs.getTimestamp("fecha_inicio") %></td>
                                                    <td><%= rs.getString("categoria") %></td>
                                                    <td><%= rs.getBigDecimal("recompensa_duts") %> DUTS</td>
                                                    <td>
                                                        <form method="post" action="procesar.jsp">
                                                            <input type="hidden" name="accion" value="inscribir">
                                                            <input type="hidden" name="evento_id"
                                                                    value="<%= rs.getInt("id") %>">
                                                            <button class="btn btn-sm btn-success">Inscribirme</button>
                                                        </form>
                                                    </td>
                                                </tr>
                                    <%
                                                }
                                            }
                                        } catch (Exception e) {
                                    %>
                                        <tr>
                                            <td colspan="5">No se pudieron consultar los eventos.</td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                        <h5 class="mt-4">Mis inscripciones</h5>
                        <div class="table-responsive">
                            <table class="table table-sm">
                                <thead>
                                    <tr>
                                        <th>Evento</th>
                                        <th>Estado</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        try (Connection cn = conectarBD();
                                                PreparedStatement ps = cn.prepareStatement("SELECT i.id,i.estado,e.titulo FROM inscripciones i JOIN eventos e ON e.id=i.evento_id WHERE i.usuario_id=? ORDER BY i.fecha_inscripcion DESC")) {
                                            ps.setInt(1, usuarioId);
                                            try (ResultSet rs = ps.executeQuery()) {
                                                while (rs.next()) {
                                    %>
                                                <tr>
                                                    <td><%= rs.getString("titulo") %></td>
                                                    <td><%= rs.getString("estado") %></td>
                                                    <td>
                                                        <% if ("INSCRITO".equals(rs.getString("estado"))) { %>
                                                            <form method="post" action="procesar.jsp">
                                                                <input type="hidden" name="accion"
                                                                        value="cancelarInscripcion">
                                                                <input type="hidden" name="inscripcion_id"
                                                                        value="<%= rs.getInt("id") %>">
                                                                <button class="btn btn-sm btn-outline-danger">Cancelar</button>
                                                            </form>
                                                        <% } %>
                                                    </td>
                                                </tr>
                                    <%
                                                }
                                            }
                                        } catch (Exception e) {
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    <% } else if ("movimientos".equals(vista)) { %>
                        <h3>Movimientos y promedios DUTS</h3>
                        <div class="card card-body mb-3">
                            <h5>Transferir DUTS</h5>
                            <form method="post" action="procesar.jsp" class="row g-2">
                                <input type="hidden" name="accion" value="transferir">
                                <div class="col-md-5">
                                    <input name="correo" type="email" class="form-control"
                                            placeholder="Correo del estudiante" required>
                                </div>
                                <div class="col-md-4">
                                    <input name="monto" type="number" min="0.01" step="0.01" class="form-control"
                                            placeholder="Cantidad DUTS" required>
                                </div>
                                <div class="col-md-3">
                                    <button class="btn btn-primary">Transferir</button>
                                </div>
                            </form>
                        </div>
                        <div class="card card-body mb-3">
                            <h5>Promedios de DUTS recibidos</h5>
                            <div class="table-responsive">
                                <table class="table">
                                    <tr>
                                        <th>Periodo</th>
                                        <th>Promedio diario</th>
                                    </tr>
                                    <%
                                        String[] periodos = {"SEMANA", "MES", "SEMESTRE", "ANIO"};
                                        String[] sql = {"7 DAY", "1 MONTH", "6 MONTH", "1 YEAR"};
                                        for (int i=0; i<periodos.length; i++) {
                                            BigDecimal totalPeriodo=BigDecimal.ZERO;
                                            int dias=1;
                                            try (Connection cn=conectarBD();
                                                    PreparedStatement ps=cn.prepareStatement("SELECT COALESCE(SUM(monto),0),GREATEST(DATEDIFF(CURDATE(),DATE_SUB(CURDATE(),INTERVAL "
                                                    + sql[i] + ")),1) FROM movimientos WHERE usuario_id=? AND tipo IN ('ABONO','TRANSFERENCIA_RECIBO','AJUSTE_CREDITO') AND fecha>=DATE_SUB(NOW(),INTERVAL "
                                                    + sql[i] + ")")) {
                                                ps.setInt(1, usuarioId);
                                                try (ResultSet rs=ps.executeQuery()) {
                                                    if (rs.next()) {
                                                        totalPeriodo=rs.getBigDecimal(1);
                                                        dias=rs.getInt(2);
                                                    }
                                                }
                                            } catch (Exception e) {
                                            }
                                    %>
                                        <tr>
                                            <td><%= periodos[i] %></td>
                                            <td>
                                                <%= totalPeriodo.divide(new BigDecimal(Math.max(1,dias)),2,RoundingMode.HALF_UP) %> DUTS
                                            </td>
                                        </tr>
                                    <% } %>
                                </table>
                            </div>
                        </div>
                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>Fecha</th>
                                    <th>Tipo</th>
                                    <th>Descripción</th>
                                    <th>Monto</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement("SELECT fecha,tipo,descripcion,monto FROM movimientos WHERE usuario_id=? ORDER BY fecha DESC LIMIT 100")) {
                                        ps.setInt(1, usuarioId);
                                        try (ResultSet rs=ps.executeQuery()) {
                                            while (rs.next()) {
                                %>
                                            <tr>
                                                <td><%=rs.getTimestamp("fecha")%></td>
                                                <td><%=rs.getString("tipo")%></td>
                                                <td><%=rs.getString("descripcion")%></td>
                                                <td><%=rs.getBigDecimal("monto")%></td>
                                            </tr>
                                <%
                                            }
                                        }
                                    } catch (Exception e) {
                                    }
                                %>
                            </tbody>
                        </table>
                    <% } else if ("perfil".equals(vista)) { %>
                        <h3>Mi perfil</h3>
                        <%
                            try (Connection cn=conectarBD();
                                    PreparedStatement ps=cn.prepareStatement("SELECT documento,nombres,apellidos,correo,foto_url,programa,semestre FROM usuarios WHERE id=?")) {
                                ps.setInt(1, usuarioId);
                                try (ResultSet rs=ps.executeQuery()) {
                                    if (rs.next()) {
                        %>
                                    <form method="post" enctype="multipart/form-data" action="subirArchivo"
                                            class="card card-body">
                                        <input type="hidden" name="accion" value="perfil">
                                        <div class="text-center mb-3">
                                            <% if (rs.getString("foto_url")!=null && !rs.getString("foto_url").isEmpty()) { %>
                                                <img src="<%=rs.getString("foto_url")%>" alt="Foto de perfil"
                                                        style="width:120px;height:120px;object-fit:cover;border-radius:50%">
                                            <% } else { %>
                                                <div
                                                        class="rounded-circle bg-light border d-inline-flex align-items-center justify-content-center"
                                                        style="width:120px;height:120px">
                                                    Sin foto
                                                </div>
                                            <% } %>
                                        </div>
                                        <label>Documento</label>
                                        <input class="form-control mb-2" value="<%=rs.getString("documento")%>"
                                                disabled>
                                        <label>Nombres</label>
                                        <input class="form-control mb-2" name="nombres"
                                                value="<%=rs.getString("nombres")%>" required>
                                        <label>Apellidos</label>
                                        <input class="form-control mb-2" name="apellidos"
                                                value="<%=rs.getString("apellidos")%>" required>
                                        <label>Correo</label>
                                        <input class="form-control mb-2" type="email" name="correo"
                                                value="<%=rs.getString("correo")%>" required>
                                        <label>Programa académico</label>
                                        <input class="form-control mb-2" name="programa" maxlength="120"
                                                value="<%=rs.getString("programa") == null ? "" : rs.getString("programa")%>"
                                                required>
                                        <label>Semestre</label>
                                        <select class="form-select mb-3" name="semestre" required>
                                            <option value="">Selecciona tu semestre</option>
                                            <% for (int i=1; i<=10; i++) { %>
                                                <option value="<%=i%>" <%=rs.getInt("semestre")==i?"selected":""%>><%=i%></option>
                                            <% } %>
                                        </select>
                                        <label>Foto de perfil (JPG, PNG o WEBP; máximo 3 MB)</label>
                                        <input type="file" name="imagen" accept="image/png,image/jpeg,image/webp"
                                                class="form-control mb-3">
                                        <button class="btn btn-primary">Guardar perfil</button>
                                    </form>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                            }
                        %>
                    <% } else if ("notificaciones".equals(vista)) { %>
                        <h3>Notificaciones</h3>
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>Fecha</th>
                                    <th>Notificación</th>
                                    <th>Estado</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement("SELECT * FROM notificaciones WHERE usuario_id=? ORDER BY creada_en DESC")) {
                                        ps.setInt(1, usuarioId);
                                        try (ResultSet rs=ps.executeQuery()) {
                                            while (rs.next()) {
                                %>
                                            <tr>
                                                <td><%=rs.getTimestamp("creada_en")%></td>
                                                <td><b><%=rs.getString("titulo")%></b><br><%=rs.getString("mensaje")%></td>
                                                <td><%=rs.getInt("leida")==1?"Leída":"Nueva"%></td>
                                            </tr>
                                <%
                                            }
                                        }
                                    } catch (Exception e) {
                                    }
                                %>
                            </tbody>
                        </table>
                    <% } else if ("ranking".equals(vista)) { %>
                        <h3>Ranking e insignias</h3>
                        <h5>Estudiantes con mayor acumulado</h5>
                        <table class="table">
                            <tr>
                                <th>#</th>
                                <th>Estudiante</th>
                                <th>DUTS</th>
                            </tr>
                            <%
                                try (Connection cn=conectarBD();
                                        PreparedStatement ps=cn.prepareStatement("SELECT u.nombres,u.apellidos,b.total_acumulado FROM usuarios u JOIN billeteras b ON b.usuario_id=u.id WHERE u.estado='ACTIVO' ORDER BY b.total_acumulado DESC LIMIT 20")) {
                                    try (ResultSet rs=ps.executeQuery()) {
                                        int pos=1;
                                        while (rs.next()) {
                            %>
                                        <tr>
                                            <td><%=pos++%></td>
                                            <td><%=rs.getString(1)%> <%=rs.getString(2)%></td>
                                            <td><%=rs.getBigDecimal(3)%></td>
                                        </tr>
                            <%
                                        }
                                    }
                                } catch (Exception e) {
                                }
                            %>
                        </table>
                        <h5>Mis insignias</h5>
                        <ul class="list-group">
                            <%
                                try (Connection cn=conectarBD();
                                        PreparedStatement ps=cn.prepareStatement("SELECT i.nombre,i.descripcion FROM usuario_insignias ui JOIN insignias i ON i.id=ui.insignia_id WHERE ui.usuario_id=?")) {
                                    ps.setInt(1, usuarioId);
                                    try (ResultSet rs=ps.executeQuery()) {
                                        while (rs.next()) {
                            %>
                                        <li class="list-group-item"><b><%=rs.getString(1)%></b> - <%=rs.getString(2)%></li>
                            <%
                                        }
                                    }
                                } catch (Exception e) {
                                }
                            %>
                        </ul>
                    <% } else if ("calendario".equals(vista)) { %>
                        <h3>Calendario académico</h3>
                        <p class="text-muted">Consulta los próximos eventos y sus fechas.</p>
                        <div class="table-responsive">
                            <table class="table table-striped">
                                <thead>
                                    <tr>
                                        <th>Fecha</th>
                                        <th>Evento</th>
                                        <th>Categoría</th>
                                        <th>Lugar</th>
                                        <th>Tipo</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        try (Connection cn = conectarBD();
                                                PreparedStatement ps = cn.prepareStatement( "SELECT titulo, fecha_inicio, categoria, lugar, tipo "
                                                + "FROM eventos WHERE estado='PUBLICADO' " + "AND fecha_inicio >= CURDATE() ORDER BY fecha_inicio")) {
                                            try (ResultSet rs = ps.executeQuery()) {
                                                while (rs.next()) {
                                    %>
                                                <tr>
                                                    <td><%= rs.getTimestamp("fecha_inicio") %></td>
                                                    <td><%= rs.getString("titulo") %></td>
                                                    <td><%= rs.getString("categoria") %></td>
                                                    <td><%= rs.getString("lugar") %></td>
                                                    <td><%= rs.getString("tipo") %></td>
                                                </tr>
                                    <%
                                                }
                                            }
                                        } catch (Exception e) {
                                    %>
                                        <tr>
                                            <td colspan="5">No se pudo cargar el calendario.</td>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    <% } else if ("evaluaciones".equals(vista)) { %>
                        <h3>Evaluar eventos</h3>
                        <p class="text-muted">Puedes calificar los eventos a los que asististe.</p>
                        <%
                            try (Connection cn = conectarBD();
                                    PreparedStatement ps = cn.prepareStatement( "SELECT i.id, e.titulo FROM inscripciones i "
                                    + "JOIN eventos e ON e.id=i.evento_id "
                                    + "LEFT JOIN evaluaciones_eventos ev ON ev.inscripcion_id=i.id "
                                    + "WHERE i.usuario_id=? AND i.estado='ASISTIO' "
                                    + "AND ev.id IS NULL ORDER BY e.fecha_inicio DESC")) {
                                ps.setInt(1, usuarioId);
                                try (ResultSet rs = ps.executeQuery()) {
                                    boolean hayPendientes = false;
                                    while (rs.next()) {
                                        hayPendientes = true;
                        %>
                                    <form method="post" action="procesar.jsp" class="card card-body mb-3">
                                        <input type="hidden" name="accion" value="evaluarEvento">
                                        <input type="hidden" name="inscripcion_id" value="<%= rs.getInt("id") %>">
                                        <h5><%= rs.getString("titulo") %></h5>
                                        <label class="form-label">Calificación</label>
                                        <select name="calificacion" class="form-select mb-2" required>
                                            <option value="">Selecciona de 1 a 5</option>
                                            <option value="1">1 - Mala</option>
                                            <option value="2">2 - Regular</option>
                                            <option value="3">3 - Buena</option>
                                            <option value="4">4 - Muy buena</option>
                                            <option value="5">5 - Excelente</option>
                                        </select>
                                        <label class="form-label">Comentario</label>
                                        <textarea name="comentario" class="form-control mb-2" maxlength="500"></textarea>
                                        <button class="btn btn-primary">Enviar evaluación</button>
                                    </form>
                                <%
                                    }

                                    if (!hayPendientes) {
                                %>
                                    <div class="alert alert-info">No tienes eventos pendientes por evaluar.</div>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                        %>
                            <div class="alert alert-warning">No se pudieron consultar tus evaluaciones.</div>
                        <% } %>
                    <% } else if ("soporte".equals(vista)) { %>
                        <h3>Solicitudes de soporte</h3>
                        <form method="post" action="procesar.jsp" class="card card-body">
                            <input type="hidden" name="accion" value="soporte">
                            <label>Asunto</label>
                            <input class="form-control mb-2" name="asunto" required>
                            <label>Mensaje</label>
                            <textarea class="form-control mb-3" name="mensaje" required></textarea>
                            <button class="btn btn-primary">Enviar solicitud</button>
                        </form>
                    <% } else if ("noticias".equals(vista)) { %>
                        <h3>Noticias y novedades</h3>
                        <%
                            try (Connection cn=conectarBD();
                                    PreparedStatement ps=cn.prepareStatement("SELECT titulo,resumen,contenido,fecha_publicacion FROM noticias WHERE estado='PUBLICADA' ORDER BY fecha_publicacion DESC")) {
                                try (ResultSet rs=ps.executeQuery()) {
                                    while (rs.next()) {
                        %>
                                    <div class="card card-body mb-2">
                                        <h5><%=rs.getString(1)%></h5>
                                        <p><%=rs.getString(2)%></p>
                                        <p><%=rs.getString(3)%></p>
                                        <small><%=rs.getTimestamp(4)%></small>
                                    </div>
                        <%
                                    }
                                }
                            } catch (Exception e) {
                            }
                        %>
                    <% } %>
                </main>
            </div>
        </div>
        <footer class="uts-footer">
            <div class="container">
                <strong>DUTS · Plataforma estudiantil UTS</strong><br> Universitaria Tecnológica de Santander · ¡Lo hacemos posible!
            </div>
        </footer>
    </body>
</html>
