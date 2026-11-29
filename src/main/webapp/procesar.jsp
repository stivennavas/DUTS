<%@ page contentType="text/html;charset=UTF-8" import="java.sql.*,java.math.*" %>
<%@ include file="conexion.jsp" %>
<%
    Integer usuarioId=(Integer)session.getAttribute("usuarioId");
    if (usuarioId==null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String rol=String.valueOf(session.getAttribute("rol"));
    String accion=request.getParameter("accion");
    if ("exportar".equals(accion) && "ADMINISTRADOR".equals(session.getAttribute("rol"))) {
        // ACCION: exportar
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=movimientos_duts.csv");
        out.print("usuario_id,tipo,monto,descripcion,fecha\n");
        try (Connection cx=conectarBD();
                PreparedStatement q=cx.prepareStatement("SELECT usuario_id,tipo,monto,descripcion,fecha FROM movimientos ORDER BY fecha DESC");
                ResultSet r=q.executeQuery()) {
            while (r.next()) {
                out.print(r.getInt(1) + "," + r.getString(2) + "," + r.getBigDecimal(3) + ",\""
                        + (r.getString(4)==null?"":r.getString(4).replace("\"", "\"\"")) + "\","
                        + r.getTimestamp(5) + "\n");
            }
        }

        return;
    }

    String destino="ESTUDIANTE".equals(rol)?"estudiante.jsp":"administrador.jsp";
    String mensaje="Operación realizada.";
    try (Connection cn=conectarBD()) {
        if ("inscribir".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: inscribir
            int evento=Integer.parseInt(request.getParameter("evento_id"));
            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO inscripciones(evento_id,usuario_id) SELECT id,? FROM eventos WHERE id=? AND estado='PUBLICADO' AND fecha_inicio>NOW() AND (cupos=0 OR (SELECT COUNT(*) FROM inscripciones WHERE evento_id=id AND estado='INSCRITO')<cupos)")) {
                ps.setInt(1, usuarioId);
                ps.setInt(2, evento);
                if (ps.executeUpdate()!=1)throw new Exception("No fue posible inscribirse.");
            }
        } else if ("cancelarInscripcion".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: cancelarInscripcion
            try (PreparedStatement ps=cn.prepareStatement("UPDATE inscripciones SET estado='CANCELADO' WHERE id=? AND usuario_id=? AND estado='INSCRITO'")) {
                ps.setInt(1, Integer.parseInt(request.getParameter("inscripcion_id")));
                ps.setInt(2, usuarioId);
                ps.executeUpdate();
            }
        } else if ("transferir".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: transferir
            int destinoId;
            BigDecimal monto=new BigDecimal(request.getParameter("monto"));
            if (monto.signum()<=0)throw new Exception("Monto inválido.");
            cn.setAutoCommit(false);
            try (PreparedStatement ps=cn.prepareStatement("SELECT id FROM usuarios WHERE correo=? AND rol='ESTUDIANTE' AND estado='ACTIVO'")) {
                ps.setString(1, request.getParameter("correo"));
                try (ResultSet rs=ps.executeQuery()) {
                    if (!rs.next())throw new Exception("Destinatario no encontrado.");
                    destinoId=rs.getInt(1);
                }
            }

            if (destinoId==usuarioId)throw new Exception("No puedes transferirte a ti mismo.");
            // Descontar al emisor tanto del saldo disponible como del total acumulado.
            try (PreparedStatement ps=cn.prepareStatement("UPDATE billeteras SET saldo_disponible=saldo_disponible-?, total_acumulado=GREATEST(total_acumulado-?,0) WHERE usuario_id=? AND saldo_disponible>=?")) {
                ps.setBigDecimal(1, monto);
                ps.setBigDecimal(2, monto);
                ps.setInt(3, usuarioId);
                ps.setBigDecimal(4, monto);
                if (ps.executeUpdate()!=1)throw new Exception("Saldo insuficiente o billetera no encontrada.");
            }

            // El destinatario recibe los DUTS: se incrementan sus dos valores.
            try (PreparedStatement ps=cn.prepareStatement("UPDATE billeteras SET saldo_disponible=saldo_disponible+?, total_acumulado=total_acumulado+? WHERE usuario_id=?")) {
                ps.setBigDecimal(1, monto);
                ps.setBigDecimal(2, monto);
                ps.setInt(3, destinoId);
                if (ps.executeUpdate()!=1)throw new Exception("No se encontró la billetera del destinatario.");
            }

            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO movimientos(usuario_id,tipo,monto,descripcion) VALUES(?,?,?,?)")) {
                ps.setInt(1, usuarioId);
                ps.setString(2, "TRANSFERENCIA_ENVIO");
                ps.setBigDecimal(3, monto);
                ps.setString(4, "Transferencia enviada");
                ps.executeUpdate();
                ps.setInt(1, destinoId);
                ps.setString(2, "TRANSFERENCIA_RECIBO");
                ps.setBigDecimal(3, monto);
                ps.setString(4, "Transferencia recibida");
                ps.executeUpdate();
            }

            cn.commit();
            cn.setAutoCommit(true);
        } else if ("perfil".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: perfil
            try (PreparedStatement ps=cn.prepareStatement("UPDATE usuarios SET nombres=?,apellidos=?,correo=?,programa=?,semestre=? WHERE id=?")) {
                ps.setString(1, request.getParameter("nombres"));
                ps.setString(2, request.getParameter("apellidos"));
                ps.setString(3, request.getParameter("correo"));
                ps.setString(4, request.getParameter("programa"));
                ps.setInt(5, Integer.parseInt(request.getParameter("semestre")));
                ps.setInt(6, usuarioId);
                ps.executeUpdate();
            }
        } else if ("soporte".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: soporte
            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO solicitudes_soporte(usuario_id,asunto,mensaje) VALUES(?,?,?)")) {
                ps.setInt(1, usuarioId);
                ps.setString(2, request.getParameter("asunto"));
                ps.setString(3, request.getParameter("mensaje"));
                ps.executeUpdate();
            }
        } else if ("evaluarEvento".equals(accion) && "ESTUDIANTE".equals(rol)) {
            // ACCION: evaluarEvento
            int inscripcionId = Integer.parseInt(request.getParameter("inscripcion_id"));
            int calificacion = Integer.parseInt(request.getParameter("calificacion"));
            String comentario = request.getParameter("comentario");
            if (calificacion < 1 || calificacion > 5) {
                throw new Exception("La calificación debe estar entre 1 y 5.");
            }

            try (PreparedStatement ps = cn.prepareStatement( "INSERT INTO evaluaciones_eventos "
                    + "(inscripcion_id, calificacion, comentario) " + "SELECT id, ?, ? FROM inscripciones "
                    + "WHERE id = ? AND usuario_id = ? AND estado = 'ASISTIO'")) {
                ps.setInt(1, calificacion);
                ps.setString(2, comentario);
                ps.setInt(3, inscripcionId);
                ps.setInt(4, usuarioId);
                if (ps.executeUpdate() != 1) {
                    throw new Exception("Solo puedes evaluar un evento al que asististe y una sola vez.");
                }
            }

            destino = "estudiante.jsp?vista=evaluaciones";
        } else if (("crearEvento".equals(accion) || "guardarEvento".equals(accion))
                && "ADMINISTRADOR".equals(rol)) {
            String idEvento=request.getParameter("id");
            String sqlEvento=(idEvento==null
                    || idEvento.isEmpty()) ? "INSERT INTO eventos(titulo,descripcion,tipo,lugar,categoria,fecha_inicio,cupos,costo_duts,recompensa_duts) VALUES(?,?,?,?,?,?,?,?,?)" : "UPDATE eventos SET titulo=?,descripcion=?,tipo=?,lugar=?,categoria=?,fecha_inicio=?,cupos=?,costo_duts=?,recompensa_duts=? WHERE id=?";
            try (PreparedStatement ps=cn.prepareStatement(sqlEvento)) {
                ps.setString(1, request.getParameter("titulo"));
                ps.setString(2, request.getParameter("descripcion"));
                ps.setString(3, request.getParameter("tipo"));
                ps.setString(4, request.getParameter("lugar"));
                ps.setString(5, request.getParameter("categoria"));
                ps.setString(6, request.getParameter("fecha_inicio").replace('T', ' '));
                ps.setInt(7, Integer.parseInt(request.getParameter("cupos")==null
                        || request.getParameter("cupos").isEmpty()?"0":request.getParameter("cupos")));
                ps.setBigDecimal(8, new BigDecimal(request.getParameter("costo")));
                ps.setBigDecimal(9, new BigDecimal(request.getParameter("recompensa")));
                if (idEvento!=null && !idEvento.isEmpty())ps.setInt(10, Integer.parseInt(idEvento));
                ps.executeUpdate();
            }
        } else if ("cancelarEvento".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: cancelarEvento
            try (PreparedStatement ps=cn.prepareStatement("UPDATE eventos SET estado='CANCELADO' WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(request.getParameter("id")));
                ps.executeUpdate();
            }
        } else if ("asistencia".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: asistencia
            cn.setAutoCommit(false);
            int ins=Integer.parseInt(request.getParameter("inscripcion_id"));
            int uid=-1, eid=-1;
            BigDecimal recompensa=BigDecimal.ZERO;
            try (PreparedStatement ps=cn.prepareStatement("SELECT i.usuario_id,i.evento_id,e.recompensa_duts FROM inscripciones i JOIN eventos e ON e.id=i.evento_id WHERE i.id=? AND i.estado='INSCRITO' FOR UPDATE")) {
                ps.setInt(1, ins);
                try (ResultSet rs=ps.executeQuery()) {
                    if (rs.next()) {
                        uid=rs.getInt(1);
                        eid=rs.getInt(2);
                        recompensa=rs.getBigDecimal(3);
                    }
                }
            }

            if (uid<0)throw new Exception("Asistencia ya procesada o inscripción no existe.");
            try (PreparedStatement ps=cn.prepareStatement("UPDATE inscripciones SET estado='ASISTIO' WHERE id=? AND estado='INSCRITO'")) {
                ps.setInt(1, ins);
                if (ps.executeUpdate()!=1)throw new Exception("No se pudo confirmar.");
            }

            acreditar(cn, uid, eid, recompensa);
            cn.commit();
            cn.setAutoCommit(true);
        } else if ("crearNoticia".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: crearNoticia
            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO noticias(titulo,resumen,contenido) VALUES(?,?,?)")) {
                ps.setString(1, request.getParameter("titulo"));
                ps.setString(2, request.getParameter("resumen"));
                ps.setString(3, request.getParameter("contenido"));
                ps.executeUpdate();
            }
        } else if ("ocultarNoticia".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: ocultarNoticia
            try (PreparedStatement ps=cn.prepareStatement("UPDATE noticias SET estado='OCULTA' WHERE id=?")) {
                ps.setInt(1, Integer.parseInt(request.getParameter("id")));
                ps.executeUpdate();
            }
        } else if ("categoria".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: categoria
            try (PreparedStatement ps=cn.prepareStatement("INSERT IGNORE INTO categorias_eventos(nombre) VALUES(?)")) {
                ps.setString(1, request.getParameter("nombre"));
                ps.executeUpdate();
            }
        } else if ("ajuste".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: ajuste
            int uid=Integer.parseInt(request.getParameter("usuario_id"));
            BigDecimal monto=new BigDecimal(request.getParameter("monto"));
            String tipo=monto.signum()>=0?"AJUSTE_CREDITO":"AJUSTE_DEBITO";
            BigDecimal valor=monto.abs();
            if (monto.signum()>=0) {
                try (PreparedStatement ps=cn.prepareStatement("UPDATE billeteras SET saldo_disponible=saldo_disponible+?,total_acumulado=total_acumulado+? WHERE usuario_id=?")) {
                    ps.setBigDecimal(1, valor);
                    ps.setBigDecimal(2, valor);
                    ps.setInt(3, uid);
                    ps.executeUpdate();
                }
            } else {
                try (PreparedStatement ps=cn.prepareStatement("UPDATE billeteras SET saldo_disponible=saldo_disponible-?,total_acumulado=GREATEST(total_acumulado-?,0) WHERE usuario_id=? AND saldo_disponible>=?")) {
                    ps.setBigDecimal(1, valor);
                    ps.setBigDecimal(2, valor);
                    ps.setInt(3, uid);
                    ps.setBigDecimal(4, valor);
                    if (ps.executeUpdate()!=1)throw new Exception("Saldo insuficiente.");
                }
            }

            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO movimientos(usuario_id,tipo,monto,descripcion) VALUES(?,?,?,?)")) {
                ps.setInt(1, uid);
                ps.setString(2, tipo);
                ps.setBigDecimal(3, valor);
                ps.setString(4, "Ajuste administrativo DUTS");
                ps.executeUpdate();
            }
        } else if ("cerrarSoporte".equals(accion) && "ADMINISTRADOR".equals(rol)) {
            // ACCION: cerrarSoporte
            try (PreparedStatement ps=cn.prepareStatement("UPDATE solicitudes_soporte SET estado='CERRADA' WHERE id=?")) {
                ps.setLong(1, Long.parseLong(request.getParameter("id")));
                ps.executeUpdate();
            }
        } else {
            throw new Exception("Acción no permitida.");
        }
    } catch (Exception e) {
        mensaje="No se pudo completar: " + e.getMessage();
    }

    session.setAttribute("mensajeDuts", mensaje);
    response.sendRedirect(destino);
%>
<%!
    private void acreditar(Connection cn, int usuario, int evento, BigDecimal recompensa) throws Exception {
        if (recompensa==null) recompensa=BigDecimal.ZERO;
        if (recompensa.signum()>0) {
            try (PreparedStatement ps=cn.prepareStatement("UPDATE billeteras SET saldo_disponible=saldo_disponible+?,total_acumulado=total_acumulado+? WHERE usuario_id=?")) {
                ps.setBigDecimal(1, recompensa);
                ps.setBigDecimal(2, recompensa);
                ps.setInt(3, usuario);
                if (ps.executeUpdate()!=1)throw new Exception("Billetera no encontrada.");
            }

            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO movimientos(usuario_id,tipo,monto,descripcion,referencia) VALUES(?,'ABONO',?,?,?)")) {
                ps.setInt(1, usuario);
                ps.setBigDecimal(2, recompensa);
                ps.setString(3, "Recompensa por asistencia verificada");
                ps.setString(4, "EVENTO-" + evento);
                ps.executeUpdate();
            }

            try (PreparedStatement ps=cn.prepareStatement("INSERT INTO notificaciones(usuario_id,titulo,mensaje) VALUES(?,?,?)")) {
                ps.setInt(1, usuario);
                ps.setString(2, "Ganaste DUTS");
                ps.setString(3, "Se acreditaron " + recompensa + " DUTS por tu asistencia.");
                ps.executeUpdate();
            }

            try (PreparedStatement ps=cn.prepareStatement("INSERT IGNORE INTO usuario_insignias(usuario_id,insignia_id) SELECT ?,id FROM insignias WHERE minimo_duts <= (SELECT total_acumulado FROM billeteras WHERE usuario_id=?)")) {
                ps.setInt(1, usuario);
                ps.setInt(2, usuario);
                ps.executeUpdate();
            }
        }
    }
%>
