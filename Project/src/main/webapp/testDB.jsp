<%@ page import="java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Database Connection Test</title>
</head>
<body>
    <h2>Testing Database Connection</h2>
    <%
        String url = "jdbc:mysql://localhost:3306/mydb"; // Replace with your database name
        String user = "root"; // Replace with your MySQL username
        String password = "1234"; // Replace with your MySQL password

        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, user, password);
            out.println("<p style='color:green;'>Database connected successfully!</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>Database connection failed: " + e.getMessage() + "</p>");
        } finally {
            if (conn != null) {
                try { conn.close(); } catch (SQLException e) { e.printStackTrace(); }
            }
        }
    %>
</body>
</html>
