<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    // Database connection details
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore"; // Change to your database
    String dbUser = "root"; // Your MySQL username
    String dbPassword = "1234"; // Your MySQL password

    // Get form input
    String email = request.getParameter("email");
    String password = request.getParameter("password");

    boolean isValidAdmin = false;

    if (email != null && password != null) {
        try {
            // Load MySQL JDBC Driver
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Establish connection
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);
            String sql = "SELECT * FROM admins WHERE email = ? AND password = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, password);

            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                isValidAdmin = true;
                session.setAttribute("adminLoggedIn", true);
                response.sendRedirect("admin.jsp");
            } else {
                request.setAttribute("error", "Invalid email or password.");
            }

            // Close connections
            rs.close();
            stmt.close();
            conn.close();
        } catch (Exception e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: url('https://t4.ftcdn.net/jpg/09/38/28/27/360_F_938282702_i9PzjicEY9Wjs2t2hlR9Qiqrhs6Q7WDd.jpg') no-repeat center center/cover;
            background-size: cover;
            height: 100vh;
            margin: 0;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .container {
            width: 400px; /* Fixed width to prevent shrinking */
            padding: 20px;
            background: beige;
            border-radius: 8px;
            box-shadow: 2px 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        .form-group { margin-bottom: 15px; text-align: left; }
        .form-group label { display: block; font-weight: bold; }
        .form-group input { width: 100%; padding: 8px; margin-top: 5px; }
        .btn-container { display: flex; justify-content: space-between; gap: 10px; margin-top: 10px; }
        .btn { padding: 10px; border: none; cursor: pointer; width: 100%; }
        .login-btn { background: blue; color: white; }
        .login-btn:hover { background: darkblue; }
        .cancel-btn { background: red; color: white; }
        .cancel-btn:hover { background: darkred; }
    </style>
</head>
<body>

    <div class="container">
        <h2>Admin Login</h2>

        <% if (request.getAttribute("error") != null) { %>
            <script>
                Swal.fire({ icon: 'error', title: 'Oops...', text: '<%= request.getAttribute("error") %>' });
            </script>
        <% } %>

        <form method="post">
            <div class="form-group">
                <label>Email:</label>
                <input type="email" name="email" required>
            </div>
            <div class="form-group">
                <label>Password:</label>
                <input type="password" name="password" required>
            </div>
            <div class="btn-container">
                <button type="submit" class="btn login-btn">Login</button>
                <button type="button" class="btn cancel-btn" onclick="window.location.href='index.jsp'">Cancel</button>
            </div>
        </form>
    </div>

</body>
</html>
