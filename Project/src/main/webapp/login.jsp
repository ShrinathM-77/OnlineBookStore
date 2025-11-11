<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%
    String email = request.getParameter("email");
    String password = request.getParameter("password");
    String redirectPage = request.getParameter("redirect");

    // Default redirect to checkout.jsp after login
    if (redirectPage == null || redirectPage.isEmpty()) {
        redirectPage = "checkout.jsp";
    }

    boolean loginSuccess = false;
    String userName = "";

    if (email != null && password != null) {
        try {
            // Database Connection
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/bookstore", "root", "1234");

            // SQL Query to check user credentials
            String sql = "SELECT name FROM users WHERE email = ? AND password = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, password);
            ResultSet rs = stmt.executeQuery();

            // If user exists, set session attributes
            if (rs.next()) {
                loginSuccess = true;
                userName = rs.getString("name");
                session.setAttribute("customerEmail", email);
                session.setAttribute("loggedInUser", userName);
            }

            // Close resources
            rs.close();
            stmt.close();
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Redirect based on login success
        if (loginSuccess) {
%>
            <script>
                alert("Login successful! Redirecting to checkout...");
                window.location.href = "<%= redirectPage %>";
            </script>
<%
        } else {
%>
            <script>
                alert("Invalid email or password. Please try again.");
                window.history.back();
            </script>
<%
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login</title>
    <link rel="stylesheet" href="styles.css">
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f4f4; text-align: center; }
        .container { max-width: 400px; margin: 100px auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); }
        h2 { color: #333; }
        input { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ccc; border-radius: 5px; }
        .btn { background: #28a745; color: white; padding: 10px; border: none; width: 100%; cursor: pointer; }
        .btn:hover { background: #218838; }
        .cancel-btn { background: #dc3545; margin-top: 10px; }
        .cancel-btn:hover { background: #c82333; }
    </style>
</head>

<body>

    <div class="container">
        <h2>🔐 Login</h2>
        <form method="POST" action="login.jsp">
            <input type="email" name="email" placeholder="Enter Email" required>
            <input type="password" name="password" placeholder="Enter Password" required>
            <input type="hidden" name="redirect" value="<%= request.getParameter("redirect") != null ? request.getParameter("redirect") : "checkout.jsp" %>">
            <button type="submit" class="btn">Login</button>
        </form>
        <button onclick="window.location.href='index.jsp'" class="btn cancel-btn">Cancel</button>
    </div>

    <%-- Show SweetAlert for login success --%>
    <% if (request.getParameter("loginSuccess") != null) { %>
        <script>
            Swal.fire({
                title: "Login Successful!",
                text: "Redirecting to checkout...",
                icon: "success",
                confirmButtonText: "OK"
            }).then(() => {
                window.location.href = "<%= redirectPage %>";
            });
        </script>
    <% } %>

</body>
</html>
