<%@ page import="java.sql.Connection,java.sql.DriverManager" %>
<%!
private Connection conectarBD() throws Exception {
    Class.forName("com.mysql.cj.jdbc.Driver");
    return DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/duts_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true",
            "root", ""
        );
}
%>
