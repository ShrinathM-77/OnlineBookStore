<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    // Database credentials
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore";
    String dbUser = "root";  // Change if needed
    String dbPassword = "1234";  // Change if needed

    // Retrieve customer details from form
    String customerName = request.getParameter("name");
    String email = request.getParameter("email");
    String address = request.getParameter("address");

    boolean checkoutSuccess = false;

    if (customerName != null && email != null && address != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);

            // Insert customer details into database
            String sql = "INSERT INTO customers (name, email, address) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE address = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, customerName);
            stmt.setString(2, email);
            stmt.setString(3, address);
            stmt.setString(4, address); // Update address if email already exists

            int rowsInserted = stmt.executeUpdate();
            stmt.close();
            conn.close();

            if (rowsInserted > 0) {
                checkoutSuccess = true;
                // Store customer details in session
                session.setAttribute("customerName", customerName);
                session.setAttribute("customerEmail", email);
                session.setAttribute("customerAddress", address);
                response.sendRedirect("orderconfirmation.jsp"); // Redirect to order confirmation page
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f8f8f8; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); margin-top: 50px; }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; font-weight: bold; }
        .form-group input, .form-group textarea { width: 100%; padding: 8px; margin-top: 5px; }
        .btn { background: green; color: white; padding: 10px; border: none; cursor: pointer; width: 100%; }
        .btn:hover { background: darkgreen; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Checkout</h2>
        <form method="post">
            <div class="form-group">
                <label>Name:</label>
                <input type="text" name="name" required>
            </div>
            <div class="form-group">
                <label>Email:</label>
                <input type="email" name="email" required>
            </div>
            <div class="form-group">
                <label>Address:</label>
                <textarea name="address" required></textarea>
            </div>
            <button type="submit" class="btn">Proceed to Order Confirmation</button>
        </form>
    </div>

    <% if (!checkoutSuccess && request.getMethod().equalsIgnoreCase("POST")) { %>
        <script>
            Swal.fire({
                icon: 'error',
                title: 'Checkout Failed!',
                text: 'Something went wrong. Please try again.',
                confirmButtonColor: '#d33',
                confirmButtonText: 'OK'
            });
        </script>
    <% } %>

</body>
</html>
