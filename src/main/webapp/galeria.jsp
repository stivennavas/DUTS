<%@ page contentType="text/html;charset=UTF-8" import="java.io.File,java.net.URLEncoder,java.util.ArrayList,java.util.Collections,java.util.List" %>
<%@ include file="seguridad.jsp" %>
<%
    Integer usuarioIdGaleria = (Integer) session.getAttribute("usuarioId");
    if (usuarioIdGaleria == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String rolGaleria = String.valueOf(session.getAttribute("rol"));
    boolean esAdminGaleria = "ADMINISTRADOR".equals(rolGaleria);
    if (!esAdminGaleria && !"ESTUDIANTE".equals(rolGaleria)) {
        response.sendError(403);
        return;
    }

    List<String> imagenesGaleria = new ArrayList<String>();
    String[] carpetasGaleria = {"/img/galeria", "/uploads/galeria"};
    String[] prefijosGaleria = {"img/galeria/", "uploads/galeria/"};
    for (int c = 0; c < carpetasGaleria.length; c++) {
        String rutaFisica = application.getRealPath(carpetasGaleria[c]);
        if (rutaFisica == null) continue;
        File carpeta = new File(rutaFisica);
        File[] archivos = carpeta.listFiles();
        if (archivos == null) continue;
        for (int i = 0; i < archivos.length; i++) {
            if (!archivos[i].isFile()) continue;
            String nombre = archivos[i].getName();
            String extension = nombre.toLowerCase();
            if (extension.endsWith(".jpg") || extension.endsWith(".jpeg") || extension.endsWith(".png")
                    || extension.endsWith(".webp")) {
                imagenesGaleria.add(prefijosGaleria[c] + URLEncoder.encode(nombre, "UTF-8").replace("+", "%20"));
            }
        }
    }

    Collections.sort(imagenesGaleria);
%>
<!doctype html>
<html lang="es">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Galería UTS - DUTS</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="css/uts-watermark.css">
        <style>
            body {
                min-height: 100vh;
                display: flex;
                flex-direction: column;
            }

            .galeria-contenido {
                flex: 1 0 auto;
            }

            .uts-header {
                padding: 10px 0;
                border-bottom: 4px solid #c5d600;
                background: #fff;
            }

            .uts-header img {
                width: min(100%,220px);
                height: auto;
            }

            .uts-footer {
                background: #c5d600;
                color: #252525;
                margin-top: auto;
                padding: 18px 12px;
                text-align: center;
            }

            .foto-galeria {
                width: 100%;
                height: 250px;
                object-fit: cover;
                display: block;
            }

            .tarjeta-foto {
                overflow: hidden;
                border: 0;
                border-radius: 14px;
                box-shadow: 0 4px 14px rgba(0,0,0,.09);
            }

            .tarjeta-foto:hover {
                transform: translateY(-2px);
                transition: transform .2s ease;
            }

            .btn-duts {
                background: #c5d600;
                border-color: #c5d600;
                color: #252525;
                font-weight: 600;
            }

            .btn-duts:hover {
                background: #afbf00;
                border-color: #afbf00;
                color: #252525;
            }

            @media(max-width:576px) {
                .foto-galeria {
                    height: 210px;
                }
                .uts-header img {
                    width: min(100%,180px);
                }
            }
        </style>
    </head>
    <body class="bg-light">
        <header class="uts-header">
            <div class="container">
                <a href="index.jsp" aria-label="Inicio DUTS - UTS">
                    <img src="img/uts.png" alt="Logo UTS">
                </a>
            </div>
        </header>
        <main class="container py-4 galeria-contenido">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                <div>
                    <h2 class="mb-1">Galería UTS</h2>
                    <p class="text-muted mb-0">Imágenes de los espacios, actividades y vida universitaria.</p>
                </div>
                <a class="btn btn-outline-secondary"
                        href="<%= esAdminGaleria ? "administrador.jsp" : "estudiante.jsp" %>">
                    Volver al menú
                </a>
            </div>
            <%
                String avisoGaleria = (String) session.getAttribute("mensajeDuts");
                if (avisoGaleria != null) {
                    session.removeAttribute("mensajeDuts");
            %>
                <div class="alert alert-info"><%= avisoGaleria %></div>
            <% } %>
            <% if (esAdminGaleria) { %>
                <section class="card border-0 shadow-sm mb-4">
                    <div class="card-body">
                        <h5 class="card-title">Agregar fotografía a la galería</h5>
                        <p class="text-muted small">
                            Selecciona una fotografía institucional en formato JPG, PNG o WEBP. Tamaño máximo: 3 MB.
                        </p>
                        <form method="post" action="subirArchivo" enctype="multipart/form-data"
                                class="row g-2 align-items-end">
                            <input type="hidden" name="accion" value="galeria">
                            <div class="col-md-9">
                                <label for="imagenGaleria" class="form-label">Fotografía</label>
                                <input type="file" class="form-control" id="imagenGaleria" name="imagen"
                                        accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp" required>
                            </div>
                            <div class="col-md-3 d-grid">
                                <button type="submit" class="btn btn-duts">Cargar fotografía</button>
                            </div>
                        </form>
                    </div>
                </section>
            <% } %>
            <div class="row g-3">
                <% if (imagenesGaleria.isEmpty()) { %>
                    <div class="col-12">
                        <div class="alert alert-secondary">
                            Todavía no hay fotografías en la galería.
                            <% if (esAdminGaleria) { %>
                                Puedes agregar la primera utilizando el formulario anterior.
                            <% } else { %>
                                Pronto se publicarán imágenes institucionales.
                            <% } %>
                        </div>
                    </div>
                <%
                    } else {
                        for (int i = 0; i < imagenesGaleria.size(); i++) {
                %>
                        <div class="col-sm-6 col-lg-4">
                            <div class="card tarjeta-foto h-100">
                                <a href="<%= imagenesGaleria.get(i) %>" target="_blank" rel="noopener"
                                        aria-label="Ampliar fotografía institucional">
                                    <img src="<%= imagenesGaleria.get(i) %>" class="foto-galeria"
                                            alt="Fotografía institucional UTS" loading="lazy">
                                </a>
                            </div>
                        </div>
                <%
                        }
                    }
                %>
            </div>
        </main>
        <footer class="uts-footer">
            <strong>DUTS · Plataforma estudiantil UTS</strong><br> Unidades Tecnológicas de Santander
        </footer>
    </body>
</html>
