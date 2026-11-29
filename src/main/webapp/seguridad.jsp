<%@ page import="java.security.SecureRandom,javax.crypto.SecretKeyFactory,javax.crypto.spec.PBEKeySpec,java.util.Base64,java.security.MessageDigest" %>
<%!
private String crearHash(String clave) throws Exception {
    byte[] salt = new byte[16];
    new SecureRandom().nextBytes(salt);
    PBEKeySpec spec = new PBEKeySpec(clave.toCharArray(), salt, 120000, 256);
    byte[] hash = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
    spec.clearPassword();
    return Base64.getEncoder().encodeToString(salt) + ":" + Base64.getEncoder().encodeToString(hash);
}
private boolean verificarClave(String clave, String guardada) throws Exception {
    String[] partes = guardada.split(":");
    byte[] salt = Base64.getDecoder().decode(partes[0]);
    byte[] hashOriginal = Base64.getDecoder().decode(partes[1]);
    PBEKeySpec spec = new PBEKeySpec(clave.toCharArray(), salt, 120000, hashOriginal.length * 8);
    byte[] hashNuevo = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
    spec.clearPassword();
    return MessageDigest.isEqual(hashOriginal, hashNuevo);
}
%>
