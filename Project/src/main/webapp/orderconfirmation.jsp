<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>

<%
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore";
    String dbUser = "root";
    String dbPassword = "1234";

    String customerName = (String) session.getAttribute("loggedInUser");
    String email = (String) session.getAttribute("customerEmail");
    String address = (String) session.getAttribute("customerAddress");

    List<HashMap<String, String>> cart = (List<HashMap<String, String>>) session.getAttribute("cart");

    int orderId = -1;
    double totalPrice = 0;

    if (customerName == null || email == null) {
        response.sendRedirect("checkout.jsp?error=Session+expired,+please+fill+details+again");
        return;
    }

    if (cart != null && !cart.isEmpty()) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);

            for (HashMap<String, String> book : cart) {
                totalPrice += Double.parseDouble(book.get("price")) * Integer.parseInt(book.get("quantity"));
            }

            String orderSQL = "INSERT INTO customer_orders (customer_name, email, address, total_price) VALUES (?, ?, ?, ?)";
            PreparedStatement orderStmt = conn.prepareStatement(orderSQL, Statement.RETURN_GENERATED_KEYS);
            orderStmt.setString(1, customerName);
            orderStmt.setString(2, email);
            orderStmt.setString(3, address);
            orderStmt.setDouble(4, totalPrice);

            int rowsInserted = orderStmt.executeUpdate();
            if (rowsInserted > 0) {
                ResultSet rs = orderStmt.getGeneratedKeys();
                if (rs.next()) {
                    orderId = rs.getInt(1);
                }
                rs.close();
            }
            orderStmt.close();

            if (orderId > 0) {
                String itemSQL = "INSERT INTO order_details (order_id, book_title, price, quantity) VALUES (?, ?, ?, ?)";
                PreparedStatement itemStmt = conn.prepareStatement(itemSQL);

                for (HashMap<String, String> book : cart) {
                    itemStmt.setInt(1, orderId);
                    itemStmt.setString(2, book.get("title"));
                    itemStmt.setDouble(3, Double.parseDouble(book.get("price")));
                    itemStmt.setInt(4, Integer.parseInt(book.get("quantity")));
                    itemStmt.executeUpdate();
                }
                itemStmt.close();
            }

            conn.close();
            session.removeAttribute("cart");

        } catch (Exception e) {
            out.println("<p>❌ Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    } else {
        response.sendRedirect("cart.jsp?error=Cart+is+empty,+please+add+items");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Order Confirmation</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f8f8f8; }
        .container { max-width: 800px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); margin-top: 50px; }
        h2 { color: green; }
        .book-item { display: flex; justify-content: space-between; padding: 10px; border-bottom: 1px solid #ddd; }
        .total { font-weight: bold; font-size: 18px; }
        .home-btn { display: block; text-align: center; background: blue; color: white; padding: 10px; margin-top: 20px; text-decoration: none; border-radius: 5px; }
    </style>
</head>
<body>
    <div class="container">
        <h2>🎉 Order Confirmed!</h2>
        <p>Thank you, <strong><%= customerName %></strong>. Your order has been placed successfully.</p>

        <p><strong>Order ID:</strong> #<%= orderId %></p>
        <p><strong>Email:</strong> <%= email %></p>
        <p><strong>Shipping Address:</strong> <%= address %></p>

        <h3>📚 Ordered Items:</h3>
        <div>
            <% if (cart != null) {
                for (HashMap<String, String> book : cart) { %>
                    <div class="book-item">
                        <span><strong><%= book.get("title") %></strong> - ₹<%= book.get("price") %> (x<%= book.get("quantity") %>)</span>
                    </div>
            <%  } } %>
        </div>

        <p class="total">Total Price: ₹<%= totalPrice %></p>

        <a href="index.jsp" class="home-btn">🏠 Return to Home</a>
    </div>
</body>
</html>
