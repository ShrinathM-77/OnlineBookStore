<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    // Database credentials
    String jdbcURL = "jdbc:mysql://localhost:3306/bookstore";
    String dbUser = "root";  // Change if needed
    String dbPassword = "1234";  // Change if needed

    // Get the logged-in user's email from session
    String userEmail = (String) session.getAttribute("customerEmail");

    // Redirect to login if user is not logged in
    if (userEmail == null) {
        response.sendRedirect("login.jsp?error=Please+log+in+to+view+order+history");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order History</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f8f8f8; margin: 0; padding: 0; }
        .container { width: 90%; max-width: 1000px; margin: auto; padding: 20px; background: white; border-radius: 8px; box-shadow: 2px 2px 10px rgba(0,0,0,0.1); margin-top: 20px; }
        h2 { color: darkblue; text-align: center; }
        .order { background: #f1f1f1; padding: 10px; margin-bottom: 20px; border-radius: 5px; }
        .order h3 { margin: 0; color: green; }
        .order-items { padding-left: 20px; }
        .no-orders { text-align: center; font-size: 16px; color: red; font-weight: bold; margin-top: 20px; }
    </style>
</head>
<body>
    <div class="container">
        <h2>📦 Your Order History</h2>

        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection(jdbcURL, dbUser, dbPassword);

                // Fetch orders for the logged-in user
                String orderSQL = "SELECT * FROM customer_orders WHERE LOWER(email) = LOWER(?) ORDER BY order_date DESC";
                PreparedStatement orderStmt = conn.prepareStatement(orderSQL);
                orderStmt.setString(1, userEmail);
                ResultSet orderRs = orderStmt.executeQuery();

                boolean hasOrders = false;

                while (orderRs.next()) {
                    hasOrders = true;
                    int orderId = orderRs.getInt("order_id");
                    String customerName = orderRs.getString("customer_name");
                    String email = orderRs.getString("email");
                    String address = orderRs.getString("address");
                    double totalPrice = orderRs.getDouble("total_price");
                    String orderDate = orderRs.getString("order_date");
        %>
                    <div class="order">
                        <h3>🆔 Order ID: <%= orderId %></h3>
                        <p><strong>Name:</strong> <%= customerName %></p>
                        <p><strong>Email:</strong> <%= email %></p>
                        <p><strong>Address:</strong> <%= address %></p>
                        <p><strong>Total Price:</strong> ₹<%= totalPrice %></p>
                        <p><strong>Order Date:</strong> <%= orderDate %></p>

                        <h4>📚 Ordered Books:</h4>
                        <ul class="order-items">
                            <%
                                String itemSQL = "SELECT book_title, price, quantity FROM order_details WHERE order_id = ?";
                                PreparedStatement itemStmt = conn.prepareStatement(itemSQL);
                                itemStmt.setInt(1, orderId);
                                ResultSet itemRs = itemStmt.executeQuery();

                                while (itemRs.next()) {
                            %>
                                <li><strong><%= itemRs.getString("book_title") %></strong> - ₹<%= itemRs.getDouble("price") %> (x<%= itemRs.getInt("quantity") %>)</li>
                            <%
                                }
                                itemRs.close();
                                itemStmt.close();
                            %>
                        </ul>
                    </div>
        <%
                }

                orderRs.close();
                orderStmt.close();
                conn.close();

                // If no orders were found, show a message
                if (!hasOrders) {
        %>
                    <p class="no-orders">No orders found for your account.</p>
        <%
                }
            } catch (Exception e) {
                out.println("<p style='color: red; font-weight: bold;'>❌ Error: " + e.getMessage() + "</p>");
                e.printStackTrace();
            }
        %>
    </div>
</body>
</html>
