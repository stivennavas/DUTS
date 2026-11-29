package com.duts.servlet;

import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

@WebServlet(name = "MediaUploadServlet", urlPatterns = {"/subirArchivo"})
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 3 * 1024 * 1024, maxRequestSize = 5 * 1024 * 1024)
public class MediaUploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private Connection conectarBD() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/duts_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true", "root", "");
    }

    private String guardarImagen(Part archivo) throws Exception {
        return guardarImagenEnCarpeta(archivo, "/uploads");
    }

    private String guardarImagenEnCarpeta(Part archivo, String carpetaRelativa) throws Exception {
        if (archivo == null || archivo.getSize() == 0) return null;
        if (archivo.getSize() > 3 * 1024 * 1024) {
            throw new Exception("La imagen supera el límite de 3 MB.");
        }

        String tipo = archivo.getContentType();
        String extension;
        if ("image/jpeg".equalsIgnoreCase(tipo)) extension = ".jpg";
        else if ("image/png".equalsIgnoreCase(tipo)) extension = ".png";
        else if ("image/webp".equalsIgnoreCase(tipo)) extension = ".webp";
        else throw new Exception("Formato no permitido. Usa JPG, PNG o WEBP.");

        String nombre = UUID.randomUUID().toString().replace("-", "") + extension;
        String rutaFisica = getServletContext().getRealPath(carpetaRelativa);
        if (rutaFisica == null) {
            throw new Exception("No se pudo ubicar la carpeta de imágenes del servidor.");
        }
        File directorio = new File(rutaFisica);
        if (!directorio.exists() && !directorio.mkdirs()) {
            throw new Exception("No se pudo crear la carpeta de imágenes.");
        }
        archivo.write(new File(directorio, nombre).getAbsolutePath());

        String prefijo = carpetaRelativa.startsWith("/") ? carpetaRelativa.substring(1) : carpetaRelativa;
        if (!prefijo.endsWith("/")) prefijo += "/";
        return prefijo + nombre;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession sesion = request.getSession(false);
        if (sesion == null || sesion.getAttribute("usuarioId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String rol = String.valueOf(sesion.getAttribute("rol"));
        String accion = request.getParameter("accion");
        Integer usuarioId = (Integer) sesion.getAttribute("usuarioId");
        String destino = "ESTUDIANTE".equals(rol) ? "estudiante.jsp?vista=perfil" : "administrador.jsp?vista=eventos";
        String mensaje = "Imagen guardada correctamente.";

        try {
            if ("perfil".equals(accion) && "ESTUDIANTE".equals(rol)) {
                destino = "estudiante.jsp?vista=perfil";
                String ruta = guardarImagen(request.getPart("imagen"));
                try (Connection cn = conectarBD()) {
                    String sql = ruta == null
                        ? "UPDATE usuarios SET nombres=?,apellidos=?,correo=?,programa=?,semestre=? WHERE id=?"
                        : "UPDATE usuarios SET nombres=?,apellidos=?,correo=?,programa=?,semestre=?,foto_url=? WHERE id=?";
                    try (PreparedStatement ps = cn.prepareStatement(sql)) {
                        ps.setString(1, request.getParameter("nombres"));
                        ps.setString(2, request.getParameter("apellidos"));
                        ps.setString(3, request.getParameter("correo"));
                        ps.setString(4, request.getParameter("programa"));
                        ps.setInt(5, Integer.parseInt(request.getParameter("semestre")));
                        if (ruta == null) ps.setInt(6, usuarioId);
                        else {
                            ps.setString(6, ruta);
                            ps.setInt(7, usuarioId);
                        }
                        ps.executeUpdate();
                    }
                }
            } else if ("evento".equals(accion) && "ADMINISTRADOR".equals(rol)) {
                destino = "administrador.jsp?vista=eventos";
                String ruta = guardarImagen(request.getPart("imagen"));
                String id = request.getParameter("id");
                String tipoEvento = request.getParameter("tipo");
                if (!"GENERAL".equals(tipoEvento) && !"PROFESIONAL".equals(tipoEvento)) {
                    throw new Exception("Selecciona un tipo de evento válido.");
                }
                String sql = (id == null || id.trim().isEmpty())
                    ? (ruta == null
                        ? "INSERT INTO eventos(titulo,descripcion,tipo,lugar,categoria,fecha_inicio,cupos,costo_duts,recompensa_duts) VALUES(?,?,?,?,?,?,?,?,?)"
                        : "INSERT INTO eventos(titulo,descripcion,tipo,lugar,categoria,fecha_inicio,cupos,costo_duts,recompensa_duts,imagen_url) VALUES(?,?,?,?,?,?,?,?,?,?)")
                    : (ruta == null
                        ? "UPDATE eventos SET titulo=?,descripcion=?,tipo=?,lugar=?,categoria=?,fecha_inicio=?,cupos=?,costo_duts=?,recompensa_duts=? WHERE id=?"
                        : "UPDATE eventos SET titulo=?,descripcion=?,tipo=?,lugar=?,categoria=?,fecha_inicio=?,cupos=?,costo_duts=?,recompensa_duts=?,imagen_url=? WHERE id=?");
                try (Connection cn = conectarBD(); PreparedStatement ps = cn.prepareStatement(sql)) {
                    ps.setString(1, request.getParameter("titulo"));
                    ps.setString(2, request.getParameter("descripcion"));
                    ps.setString(3, tipoEvento);
                    ps.setString(4, request.getParameter("lugar"));
                    ps.setString(5, request.getParameter("categoria"));
                    ps.setString(6, request.getParameter("fecha_inicio").replace('T', ' '));
                    ps.setInt(7, Integer.parseInt(request.getParameter("cupos") == null || request.getParameter("cupos").isEmpty() ? "0" : request.getParameter("cupos")));
                    ps.setBigDecimal(8, new BigDecimal(request.getParameter("costo")));
                    ps.setBigDecimal(9, new BigDecimal(request.getParameter("recompensa")));
                    int index = 10;
                    if (ruta != null) ps.setString(index++, ruta);
                    if (id != null && !id.trim().isEmpty()) ps.setInt(index, Integer.parseInt(id));
                    ps.executeUpdate();
                }
            } else if ("galeria".equals(accion) && "ADMINISTRADOR".equals(rol)) {
                destino = "galeria.jsp";
                String ruta = guardarImagenEnCarpeta(request.getPart("imagen"), "/uploads/galeria");
                if (ruta == null) throw new Exception("Selecciona una fotografía antes de cargarla.");
                mensaje = "La fotografía se agregó correctamente a la galería.";
            } else {
                throw new Exception("No tienes permiso para realizar esta operación.");
            }
        } catch (Exception e) {
            mensaje = "No se pudo guardar: " + e.getMessage();
        }

        sesion.setAttribute("mensajeDuts", mensaje);
        response.sendRedirect(destino);
    }
}
