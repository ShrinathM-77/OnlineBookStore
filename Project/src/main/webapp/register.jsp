<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    // Database credentials
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore";
    String dbUser = "root";  // Change if needed
    String dbPassword = "1234";  // Change if needed

    // Retrieve form inputs
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String password = request.getParameter("password");

    boolean registrationSuccess = false;

    if (name != null && email != null && password != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);

            // Check if email is already registered
            String checkQuery = "SELECT * FROM users WHERE email = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkQuery);
            checkStmt.setString(1, email);
            ResultSet rs = checkStmt.executeQuery();

            if (rs.next()) {
                request.setAttribute("error", "Email is already registered. Try another.");
            } else {
                // Insert new user into the database
                String insertQuery = "INSERT INTO users (name, email, password) VALUES (?, ?, ?)";
                PreparedStatement insertStmt = conn.prepareStatement(insertQuery);
                insertStmt.setString(1, name);
                insertStmt.setString(2, email);
                insertStmt.setString(3, password); // Ideally, use password hashing for security

                int rowsInserted = insertStmt.executeUpdate();
                if (rowsInserted > 0) {
                    registrationSuccess = true;
                    response.sendRedirect("login.jsp?registered=true"); // Redirect to login page
                    return;
                }
                insertStmt.close();
            }

            rs.close();
            checkStmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error. Please try again.");
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f8f8f8; margin: 0; padding: 0; }
        .container { width: 90%; max-width: 400px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); margin-top: 50px; }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; font-weight: bold; }
        .form-group input { width: 100%; padding: 8px; margin-top: 5px; }
        .btn-container { display: flex; justify-content: space-between; gap: 10px; margin-top: 10px; }
        .btn { padding: 10px; border: none; cursor: pointer; width: 100%; }
        .register-btn { background: green; color: white; }
        .register-btn:hover { background: darkgreen; }
        .cancel-btn { background: red; color: white; }
        .cancel-btn:hover { background: darkred; }
        .login-link { display: block; margin-top: 10px; text-align: center; color: blue; cursor: pointer; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Create an Account</h2>

        <% if (request.getAttribute("error") != null) { %>
            <script>
                Swal.fire({ icon: 'error', title: 'Oops...', text: '<%= request.getAttribute("error") %>' });
            </script>
        <% } %>

        <form method="post">
            <div class="form-group">
                <label>Full Name:</label>
                <input type="text" name="name" required>
            </div>
            <div class="form-group">
                <label>Email:</label>
                <input type="email" name="email" required>
            </div>
            <div class="form-group">
                <label>Password:</label>
                <input type="password" name="password" required>
            </div>
            <div class="btn-container">
                <button type="submit" class="btn register-btn">Register</button>
                <button type="button" class="btn cancel-btn" onclick="window.location.href='index.jsp'">Cancel</button>
            </div>
        </form>

        <a href="login.jsp" class="login-link">Already have an account? Login</a>
    </div>

    <% if (registrationSuccess) { %>
        <script>
            Swal.fire({ icon: 'success', title: 'Registration Successful!', text: 'You can now log in.' });
        </script>
    <% } %>

</body>
</html>

