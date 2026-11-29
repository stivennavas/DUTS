<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*,java.util.*" %>
<%@ include file="conexion.jsp" %>
<%
    Integer usuarioId = (Integer) session.getAttribute("usuarioId");
    if (usuarioId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    if (!"ADMINISTRADOR".equals(session.getAttribute("rol"))) {
        response.sendError(403);
        return;
    }

    String vista=request.getParameter("vista");
    if (vista==null) vista="inicio";
    String editarId=request.getParameter("editar");
    String editTitulo="", editDescripcion="", editTipo="GENERAL", editLugar="", editCategoria="General",
            editFecha="", editCupos="0", editCosto="0", editRecompensa="0";
    if (editarId!=null) {
        try (Connection cn=conectarBD();
                PreparedStatement ps=cn.prepareStatement("SELECT * FROM eventos WHERE id=?")) {
            ps.setInt(1, Integer.parseInt(editarId));
            try (ResultSet rs=ps.executeQuery()) {
                if (rs.next()) {
                    editTitulo=rs.getString("titulo");
                    editDescripcion=rs.getString("descripcion");
                    editTipo=rs.getString("tipo");
                    if ("OTORGA_DUTS".equals(editTipo)
                            || "PROFESIONALES".equals(editTipo)) editTipo="PROFESIONAL";
                    editLugar=rs.getString("lugar");
                    editCategoria=rs.getString("categoria");
                    editFecha=rs.getTimestamp("fecha_inicio").toLocalDateTime().toString().substring(0,
                            16).replace(' ', 'T');
                    editCupos=String.valueOf(rs.getInt("cupos"));
                    editCosto=rs.getBigDecimal("costo_duts").toString();
                    editRecompensa=rs.getBigDecimal("recompensa_duts").toString();
                }
            }
        } catch (Exception e) {
        }
    }
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>DUTS - Administración</title>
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
        <nav class="navbar navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="administrador.jsp">DUTS Administración</a>
                <a class="btn btn-outline-dark btn-sm" href="cerrarSesion.jsp">Cerrar sesión</a>
            </div>
        </nav>
        <div class="container py-4">
            <div class="row">
                <aside class="col-lg-3 mb-3">
                    <div class="list-group">
                        <a class="list-group-item" href="administrador.jsp">Resumen</a>
                        <a class="list-group-item" href="administrador.jsp?vista=eventos">Eventos y Asistencia</a>
                        <a class="list-group-item" href="administrador.jsp?vista=calendario">Calendario académico</a>
                        <a class="list-group-item" href="administrador.jsp?vista=noticias">Noticias</a>
                        <a class="list-group-item" href="administrador.jsp?vista=categorias">Categorías</a>
                        <a class="list-group-item" href="administrador.jsp?vista=usuarios">Usuarios y DUTS</a>
                        <a class="list-group-item" href="administrador.jsp?vista=reportes">Reportes</a>
                        <a class="list-group-item" href="administrador.jsp?vista=evaluaciones">Evaluaciones de eventos</a>
                        <a class="list-group-item" href="administrador.jsp?vista=soporte">Soporte</a>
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
                        <h3>Panel administrativo</h3>
                        <div class="row g-3">
                            <%
                                String[] q={"SELECT COUNT(*) FROM usuarios", "SELECT COUNT(*) FROM eventos",
                                        "SELECT COALESCE(SUM(monto),0) FROM movimientos WHERE tipo='ABONO'",
                                        "SELECT COUNT(*) FROM inscripciones WHERE estado='INSCRITO'"};
                                String[] labels={"Usuarios", "Eventos", "DUTS entregados", "Inscripciones pendientes"};
                                for (int i=0; i<q.length; i++) {
                                    long n=0;
                                    try (Connection cn=conectarBD(); Statement st=cn.createStatement(); ResultSet rs=st.executeQuery(q[i])) {
                                        if (rs.next())n=rs.getLong(1);
                                    } catch (Exception e) {
                                    }
                            %>
                                <div class="col-md-6">
                                    <div class="card card-body">
                                        <small><%=labels[i]%></small>
                                        <h3><%=n%></h3>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    <% } else if ("eventos".equals(vista)) { %>
                        <h3><%= editarId==null ? "Crear evento" : "Editar evento" %></h3>
                        <form method="post" enctype="multipart/form-data" action="subirArchivo"
                                class="card card-body mb-4">
                            <input type="hidden" name="accion" value="evento">
                            <input type="hidden" name="id" value="<%= editarId==null ? "" : editarId %>">
                            <div class="row g-2">
                                <div class="col-md-8">
                                    <input class="form-control" name="titulo" placeholder="Nombre del evento"
                                            value="<%=editTitulo%>" required>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Tipo de evento</label>
                                    <select class="form-select" name="tipo" required>
                                        <option value="GENERAL" <%= "GENERAL".equals(editTipo)?"selected":"" %>>GENERAL</option>
                                        <option value="PROFESIONAL" <%= "PROFESIONAL".equals(editTipo)?"selected":"" %>>
                                            PROFESIONAL
                                        </option>
                                    </select>
                                </div>
                                <div class="col-12">
                                    <textarea class="form-control" name="descripcion" placeholder="Descripción"><%=editDescripcion%></textarea>
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label">Categoría</label>
                                    <select class="form-select" name="categoria" required>
                                        <option value="">Seleccione una categoría</option>
                                        <%
                                            boolean categoriaActualIncluida=false;
                                            boolean hayCategorias=false;
                                            try (Connection cnCat=conectarBD();
                                                    PreparedStatement psCat=cnCat.prepareStatement("SELECT nombre FROM categorias_eventos WHERE activa=1 ORDER BY nombre");
                                                    ResultSet rsCat=psCat.executeQuery()) {
                                                while (rsCat.next()) {
                                                    hayCategorias=true;
                                                    String categoriaLista=rsCat.getString("nombre");
                                                    if (categoriaLista.equals(editCategoria))categoriaActualIncluida=true;
                                        %>
                                                <option
                                                        value="<%=categoriaLista.replace("&","&amp;").replace("\"","&quot;").replace("<","&lt;").replace(">","&gt;")%>"
                                                        <%=categoriaLista.equals(editCategoria)?"selected":""%>>
                                                    <%=categoriaLista.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;")%>
                                                </option>
                                        <%
                                                }
                                            } catch (Exception e) {
                                            }

                                            if (!hayCategorias) {
                                                String[] categoriasBase={"Académico", "Tecnológico", "Deportivo", "Cultural", "Ambiental"};
                                                for (int k=0; k<categoriasBase.length; k++) {
                                                    String categoriaLista=categoriasBase[k];
                                                    if (categoriaLista.equals(editCategoria))categoriaActualIncluida=true;
                                        %>
                                                <option value="<%=categoriaLista%>"
                                                        <%=categoriaLista.equals(editCategoria)?"selected":""%>>
                                                    <%=categoriaLista%>
                                                </option>
                                        <%
                                                }
                                            }

                                            if (!categoriaActualIncluida && editCategoria!=null && !editCategoria.trim().isEmpty()) {
                                        %>
                                            <option
                                                    value="<%=editCategoria.replace("&","&amp;").replace("\"","&quot;").replace("<","&lt;").replace(">","&gt;")%>"
                                                    selected>
                                                <%=editCategoria.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;")%>
                                            </option>
                                        <% } %>
                                    </select>
                                </div>
                                <div class="col-md-4">
                                    <input class="form-control" name="lugar" placeholder="Lugar" value="<%=editLugar%>">
                                </div>
                                <div class="col-md-4">
                                    <input type="number" min="0" class="form-control" name="cupos"
                                            placeholder="Cupos (0 ilimitado)" value="<%=editCupos%>">
                                </div>
                                <div class="col-md-6">
                                    <label>Fecha y hora</label>
                                    <input type="datetime-local" class="form-control" name="fecha_inicio"
                                            value="<%=editFecha%>" required>
                                </div>
                                <div class="col-md-3">
                                    <label>Recompensa DUTS</label>
                                    <input type="number" step="0.01" min="0" class="form-control" name="recompensa"
                                            value="<%=editRecompensa%>">
                                </div>
                                <div class="col-md-3">
                                    <label>Costo DUTS</label>
                                    <input type="number" step="0.01" min="0" class="form-control" name="costo"
                                            value="<%=editCosto%>">
                                </div>
                            </div>
                            <div class="mt-3">
                                <label class="form-label">Imagen o logo del evento (JPG, PNG o WEBP; máximo 3 MB)</label>
                                <input type="file" name="imagen" accept="image/png,image/jpeg,image/webp"
                                        class="form-control">
                            </div>
                            <button class="btn btn-primary mt-3">Guardar evento</button>
                        </form>
                        <h4>Eventos registrados</h4>
                        <div class="table-responsive">
                            <table class="table table-striped">
                                <tr>
                                    <th>Evento</th>
                                    <th>Fecha</th>
                                    <th>Recompensa</th>
                                    <th>Estado</th>
                                    <th>Acciones</th>
                                </tr>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement("SELECT * FROM eventos ORDER BY fecha_inicio DESC");
                                            ResultSet rs=ps.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                        <tr>
                                            <td>
                                                <% if (rs.getString("imagen_url")!=null && !rs.getString("imagen_url").isEmpty()) { %>
                                                    <img src="<%=rs.getString("imagen_url")%>" alt="Logo del evento"
                                                            style="width:64px;height:64px;object-fit:cover;border-radius:8px"
                                                            class="mb-1">
                                                    <br>
                                                <% } %>
                                                <%=rs.getString("titulo")%><br><small><%=rs.getString("categoria")%></small>
                                            </td>
                                            <td><%=rs.getTimestamp("fecha_inicio")%></td>
                                            <td><%=rs.getBigDecimal("recompensa_duts")%></td>
                                            <td><%=rs.getString("estado")%></td>
                                            <td>
                                                <a class="btn btn-sm btn-outline-primary mb-1"
                                                        href="administrador.jsp?vista=eventos&editar=<%=rs.getInt("id")%>">
                                                    Editar
                                                </a>
                                                <form method="post" action="procesar.jsp">
                                                    <input type="hidden" name="accion" value="cancelarEvento">
                                                    <input type="hidden" name="id" value="<%=rs.getInt("id")%>">
                                                    <button class="btn btn-sm btn-outline-danger">Cancelar</button>
                                                </form>
                                            </td>
                                        </tr>
                                <%
                                        }
                                    } catch (Exception e) {
                                    }
                                %>
                            </table>
                        </div>
                        <h4 class="mt-4">Asistencia pendiente</h4>
                        <table class="table">
                            <tr>
                                <th>Estudiante</th>
                                <th>Evento</th>
                                <th>Acción</th>
                            </tr>
                            <%
                                try (Connection cn=conectarBD();
                                        PreparedStatement ps=cn.prepareStatement("SELECT i.id,u.nombres,u.apellidos,e.titulo FROM inscripciones i JOIN usuarios u ON u.id=i.usuario_id JOIN eventos e ON e.id=i.evento_id WHERE i.estado='INSCRITO' ORDER BY e.fecha_inicio");
                                        ResultSet rs=ps.executeQuery()) {
                                    while (rs.next()) {
                            %>
                                    <tr>
                                        <td><%=rs.getString(2)%> <%=rs.getString(3)%></td>
                                        <td><%=rs.getString(4)%></td>
                                        <td>
                                            <form method="post" action="procesar.jsp">
                                                <input type="hidden" name="accion" value="asistencia">
                                                <input type="hidden" name="inscripcion_id" value="<%=rs.getInt(1)%>">
                                                <button class="btn btn-sm btn-success">Confirmar asistencia</button>
                                            </form>
                                        </td>
                                    </tr>
                            <%
                                    }
                                } catch (Exception e) {
                                }
                            %>
                        </table>
                    <% } else if ("noticias".equals(vista)) { %>
                        <h3>Publicar noticia</h3>
                        <form method="post" action="procesar.jsp" class="card card-body mb-3">
                            <input type="hidden" name="accion" value="crearNoticia">
                            <input class="form-control mb-2" name="titulo" placeholder="Título" required>
                            <textarea class="form-control mb-2" name="resumen" placeholder="Resumen"></textarea>
                            <textarea class="form-control mb-2" name="contenido" placeholder="Contenido"></textarea>
                            <button class="btn btn-primary">Publicar</button>
                        </form>
                        <h5>Noticias</h5>
                        <%
                            try (Connection cn=conectarBD();
                                    PreparedStatement ps=cn.prepareStatement("SELECT id,titulo,estado FROM noticias ORDER BY fecha_publicacion DESC");
                                    ResultSet rs=ps.executeQuery()) {
                                while (rs.next()) {
                        %>
                                <div class="d-flex justify-content-between border-bottom py-2">
                                    <span><%=rs.getString(2)%> (<%=rs.getString(3)%>)</span>
                                    <form method="post" action="procesar.jsp">
                                        <input type="hidden" name="accion" value="ocultarNoticia">
                                        <input type="hidden" name="id" value="<%=rs.getInt(1)%>">
                                        <button class="btn btn-sm btn-outline-secondary">Ocultar</button>
                                    </form>
                                </div>
                        <%
                                }
                            } catch (Exception e) {
                            }
                        %>
                    <% } else if ("categorias".equals(vista)) { %>
                        <h3>Categorías de eventos</h3>
                        <form method="post" action="procesar.jsp" class="input-group mb-3">
                            <input type="hidden" name="accion" value="categoria">
                            <input class="form-control" name="nombre" placeholder="Nueva categoría" required>
                            <button class="btn btn-primary">Agregar</button>
                        </form>
                        <ul class="list-group">
                            <%
                                try (Connection cn=conectarBD();
                                        PreparedStatement ps=cn.prepareStatement("SELECT nombre FROM categorias_eventos WHERE activa=1");
                                        ResultSet rs=ps.executeQuery()) {
                                    while (rs.next()) {
                            %>
                                    <li class="list-group-item"><%=rs.getString(1)%></li>
                            <%
                                    }
                                } catch (Exception e) {
                                }
                            %>
                        </ul>
                    <% } else if ("usuarios".equals(vista)) { %>
                        <h3>Usuarios y ajustes DUTS</h3>
                        <div class="table-responsive">
                            <table class="table">
                                <tr>
                                    <th>Estudiante</th>
                                    <th>Saldo</th>
                                    <th>Acumulado</th>
                                    <th>Ajuste</th>
                                </tr>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement("SELECT u.id,u.nombres,u.apellidos,b.saldo_disponible,b.total_acumulado FROM usuarios u JOIN billeteras b ON b.usuario_id=u.id WHERE u.rol='ESTUDIANTE'");
                                            ResultSet rs=ps.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                        <tr>
                                            <td><%=rs.getString(2)%> <%=rs.getString(3)%></td>
                                            <td><%=rs.getBigDecimal(4)%></td>
                                            <td><%=rs.getBigDecimal(5)%></td>
                                            <td>
                                                <form method="post" action="procesar.jsp" class="d-flex gap-1">
                                                    <input type="hidden" name="accion" value="ajuste">
                                                    <input type="hidden" name="usuario_id" value="<%=rs.getInt(1)%>">
                                                    <input class="form-control form-control-sm" type="number"
                                                            step="0.01" name="monto" placeholder="+/- DUTS" required>
                                                    <button class="btn btn-sm btn-primary">Aplicar</button>
                                                </form>
                                            </td>
                                        </tr>
                                <%
                                        }
                                    } catch (Exception e) {
                                    }
                                %>
                            </table>
                        </div>
                    <% } else if ("calendario".equals(vista)) { %>
                        <h3>Calendario académico</h3>
                        <p class="text-muted">Vista general de los eventos programados.</p>
                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>Fecha</th>
                                    <th>Evento</th>
                                    <th>Categoría</th>
                                    <th>Lugar</th>
                                    <th>Estado</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement("SELECT fecha_inicio,titulo,categoria,lugar,estado FROM eventos ORDER BY fecha_inicio");
                                            ResultSet rs=ps.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                        <tr>
                                            <td><%=rs.getTimestamp("fecha_inicio")%></td>
                                            <td><%=rs.getString("titulo")%></td>
                                            <td><%=rs.getString("categoria")%></td>
                                            <td><%=rs.getString("lugar")%></td>
                                            <td><%=rs.getString("estado")%></td>
                                        </tr>
                                <%
                                        }
                                    } catch (Exception e) {
                                %>
                                    <tr>
                                        <td colspan="5">No se pudo cargar el calendario.</td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else if ("evaluaciones".equals(vista)) { %>
                        <h3>Evaluaciones de eventos</h3>
                        <table class="table table-striped">
                            <thead>
                                <tr>
                                    <th>Evento</th>
                                    <th>Estudiante</th>
                                    <th>Calificación</th>
                                    <th>Comentario</th>
                                    <th>Fecha</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    try (Connection cn=conectarBD();
                                            PreparedStatement ps=cn.prepareStatement( "SELECT e.titulo,u.nombres,u.apellidos,ev.calificacion,ev.comentario,ev.fecha "
                                            + "FROM evaluaciones_eventos ev JOIN inscripciones i ON i.id=ev.inscripcion_id "
                                            + "JOIN eventos e ON e.id=i.evento_id JOIN usuarios u ON u.id=i.usuario_id "
                                            + "ORDER BY ev.fecha DESC"); ResultSet rs=ps.executeQuery()) {
                                        while (rs.next()) {
                                %>
                                        <tr>
                                            <td><%=rs.getString("titulo")%></td>
                                            <td><%=rs.getString("nombres")%> <%=rs.getString("apellidos")%></td>
                                            <td><%=rs.getInt("calificacion")%>/5</td>
                                            <td><%=rs.getString("comentario")%></td>
                                            <td><%=rs.getTimestamp("fecha")%></td>
                                        </tr>
                                <%
                                        }
                                    } catch (Exception e) {
                                %>
                                    <tr>
                                        <td colspan="5">Todavía no hay evaluaciones o no se pudieron consultar.</td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else if ("reportes".equals(vista)) { %>
                        <h3>Reportes</h3>
                        <a class="btn btn-success mb-3" href="procesar.jsp?accion=exportar">Exportar movimientos CSV</a>
                        <div class="row g-3">
                            <%
                                String[] consultas={ "SELECT COUNT(*) FROM usuarios", "SELECT COUNT(*) FROM eventos",
                                        "SELECT COUNT(*) FROM inscripciones WHERE estado='ASISTIO'",
                                        "SELECT COALESCE(SUM(monto),0) FROM movimientos WHERE tipo='ABONO'" };
                                String[] titulos={"Usuarios registrados", "Eventos creados", "Asistencias confirmadas", "DUTS entregados"};
                                for (int i=0; i<consultas.length; i++) {
                                    long valor=0;
                                    try (Connection cn=conectarBD(); Statement st=cn.createStatement();
                                            ResultSet rs=st.executeQuery(consultas[i])) {
                                        if (rs.next()) valor=rs.getLong(1);
                                    } catch (Exception e) {
                                    }
                            %>
                                <div class="col-md-6">
                                    <div class="card card-body">
                                        <small><%=titulos[i]%></small>
                                        <h3><%=valor%></h3>
                                    </div>
                                </div>
                            <% } %>
                        </div>
                    <% } else if ("soporte".equals(vista)) { %>
                        <h3>Solicitudes de soporte</h3>
                        <table class="table">
                            <tr>
                                <th>Usuario</th>
                                <th>Asunto</th>
                                <th>Mensaje</th>
                                <th>Estado</th>
                                <th></th>
                            </tr>
                            <%
                                try (Connection cn=conectarBD();
                                        PreparedStatement ps=cn.prepareStatement("SELECT s.id,u.correo,s.asunto,s.mensaje,s.estado FROM solicitudes_soporte s JOIN usuarios u ON u.id=s.usuario_id ORDER BY s.creada_en DESC");
                                        ResultSet rs=ps.executeQuery()) {
                                    while (rs.next()) {
                            %>
                                    <tr>
                                        <td><%=rs.getString(2)%></td>
                                        <td><%=rs.getString(3)%></td>
                                        <td><%=rs.getString(4)%></td>
                                        <td><%=rs.getString(5)%></td>
                                        <td>
                                            <form method="post" action="procesar.jsp">
                                                <input type="hidden" name="accion" value="cerrarSoporte">
                                                <input type="hidden" name="id" value="<%=rs.getLong(1)%>">
                                                <button class="btn btn-sm btn-outline-success">Cerrar</button>
                                            </form>
                                        </td>
                                    </tr>
                            <%
                                    }
                                } catch (Exception e) {
                                }
                            %>
                        </table>
                    <% } %>
                </main>
            </div>
        </div>
        <footer class="uts-footer">
            <div class="container">
                <strong>DUTS · Plataforma estudiantil UTS</strong>
                <br> Universitaria Tecnológica de Santander · ¡Lo hacemos posible!
            </div>
        </footer>
    </body>
</html>
