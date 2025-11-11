<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    // Check if admin is logged in
    if (session.getAttribute("adminLoggedIn") == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    // Database connection details
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore";
    String dbUser = "root";
    String dbPassword = "1234"; // Change to your MySQL password

    // Get form inputs for adding books
    String title = request.getParameter("title");
    String price = request.getParameter("price");
    String image = request.getParameter("image");

    if (title != null && price != null && image != null) {
        try {
            // Load JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Establish database connection
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);
            String sql = "INSERT INTO books (title, price, image) VALUES (?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, title);
            stmt.setString(2, price);
            stmt.setString(3, image);
            stmt.executeUpdate();

            // Close connection
            stmt.close();
            conn.close();

            // Redirect to refresh the page
            response.sendRedirect("admin.jsp?success=added");
            return;
        } catch (Exception e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
        }
    }

    // Get form input for removing books
    String bookId = request.getParameter("bookId");

    if (bookId != null) {
        try {
            // Load JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Establish database connection
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);
            String sql = "DELETE FROM books WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, bookId);
            int rowsAffected = stmt.executeUpdate();

            // Close connection
            stmt.close();
            conn.close();

            // Redirect to refresh the page
            response.sendRedirect("admin.jsp?success=" + (rowsAffected > 0 ? "removed" : "notfound"));
            return;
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
    <title>Admin Panel - Manage Books</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f8f8f8; }
        .container { max-width: 600px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; font-weight: bold; }
        .form-group input { width: 100%; padding: 8px; margin-top: 5px; }
        .btn { padding: 10px; border: none; cursor: pointer; width: 100%; }
        .add-btn { background: green; color: white; }
        .add-btn:hover { background: darkgreen; }
        .remove-btn { background: red; color: white; }
        .remove-btn:hover { background: darkred; }
        .logout-btn { background: black; color: white; }
        .logout-btn:hover { background: darkgray; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Admin Panel - Manage Books</h2>

        <% if (request.getParameter("success") != null) { %>
            <script>
                let message = "";
                if ("<%= request.getParameter("success") %>" === "added") {
                    message = "Book added successfully!";
                } else if ("<%= request.getParameter("success") %>" === "removed") {
                    message = "Book removed successfully!";
                } else {
                    message = "Book not found!";
                }
                Swal.fire({ icon: 'success', title: 'Success!', text: message });
            </script>
        <% } %>

        <% if (request.getAttribute("error") != null) { %>
            <script>
                Swal.fire({ icon: 'error', title: 'Oops...', text: '<%= request.getAttribute("error") %>' });
            </script>
        <% } %>

        <!-- Add Book Form -->
        <h3>Add a New Book</h3>
        <form method="post">
            <div class="form-group">
                <label>Book Title:</label>
                <input type="text" name="title" required>
            </div>
            <div class="form-group">
                <label>Price (₹):</label>
                <input type="number" name="price" required>
            </div>
            <div class="form-group">
                <label>Image URL:</label>
                <input type="text" name="image" required>
            </div>
            <button type="submit" class="btn add-btn">Add Book</button>
        </form>

        <hr>

        <!-- Remove Book Form -->
        <h3>Remove a Book</h3>
        <form method="post" onsubmit="return confirmDelete();">
            <div class="form-group">
                <label>Enter Book ID:</label>
                <input type="number" name="bookId" required>
            </div>
            <button type="submit" class="btn remove-btn">Remove Book</button>
        </form>

        <hr>

        <button class="btn logout-btn" onclick="window.location.href='index.jsp'">Logout</button>
    </div>

    <script>
        function confirmDelete() {
            return confirm("Are you sure you want to delete this book?");
        }
    </script>
</body>
</html>
