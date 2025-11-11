<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
    // Fetch logged-in user from session
    String loggedInUser = (String) session.getAttribute("loggedInUser");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Online Bookstore</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
            background-image: url('https://media.istockphoto.com/id/1471683196/vector/black-wavy-lines-isolated-on-white-abstract-background-design.jpg?s=612x612&w=0&k=20&c=OiEcsV3iKnIS96d2fHbVXQS-aWBeWaTfx5o_fY3Q_Rg=');
            margin: 0;
            padding: 0;
        }

        /* Navbar */
        .navbar {
            width: 100%;
            background: #333;
            padding: 15px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-sizing: border-box;
        }

        .navbar h1 {
            color: white;
            margin: 0;
            padding-left: 20px;
            font-size: 22px;
        }

        /* Search Bar */
        .search-container {
            flex: 1;
            text-align: center;
        }

        .search-container input {
            width: 60%;
            padding: 8px;
            border-radius: 5px;
            border: none;
            font-size: 14px;
        }

        .search-container button {
            background: #ff9800;
            color: white;
            padding: 8px 12px;
            border: none;
            cursor: pointer;
            font-size: 14px;
            border-radius: 5px;
        }

        /* Navigation Buttons */
        .nav-buttons {
            display: flex;
            gap: 10px;
            padding-right: 20px;
        }

        .nav-buttons button {
            background: #28a745;
            color: white;
            padding: 8px 12px;
            border: none;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s ease;
            border-radius: 5px;
        }

        .nav-buttons button:hover {
            opacity: 0.8;
        }

        /* User Profile Icon */
        .user-menu {
            position: relative;
            display: inline-block;
        }

        .user-icon {
            background: white;
            color: black;
            padding: 8px 12px;
            border-radius: 50%;
            cursor: pointer;
            font-size: 14px;
            border: none;
        }

        .dropdown-content {
            display: none;
            position: absolute;
            right: 0;
            background-color: white;
            min-width: 120px;
            box-shadow: 0px 4px 8px rgba(0, 0, 0, 0.1);
            border-radius: 5px;
            text-align: center;
            z-index: 1000;
        }

        .dropdown-content a {
            display: block;
            color: black;
            padding: 10px;
            text-decoration: none;
        }

        .dropdown-content a:hover {
            background-color: #ddd;
        }

        .user-menu:hover .dropdown-content {
            display: block;
        }

        /* Book Section */
        .books-container {
            width: 90%;
            margin: auto;
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            justify-content: center;
            padding: 20px;
        }

        .book-box {
            width: 180px;
            height: 220px;
            background: white;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
            text-align: center;
            padding: 10px;
            transition: transform 0.3s ease;
        }

        .book-box:hover {
            transform: translateY(-5px);
        }

        .book-box img {
            width: 100px;
            height: 120px;
            object-fit: cover;
            border-radius: 5px;
        }

        .book-title {
            font-size: 14px;
            font-weight: bold;
            margin-top: 5px;
        }

        .book-price {
            font-size: 13px;
            color: #28a745;
            margin-top: 3px;
        }

        .add-to-cart {
            background: #007bff;
            color: white;
            padding: 6px;
            border: none;
            cursor: pointer;
            width: 100%;
            margin-top: 5px;
            border-radius: 5px;
            font-size: 12px;
            transition: background 0.3s ease;
        }

        .add-to-cart:hover {
            background: #0056b3;
        }
        footer {
            background: #222;
            color: white;
            text-align: center;
            padding: 10px;
            position: fixed;
            bottom: 0;
            width: 100%;
        }

    </style>
</head>
<body>

    <!-- Navbar -->
    <div class="navbar">
        <h1>📚 Online Bookstore</h1>

        <div class="search-container">
            <input type="text" placeholder="Search books...">
            <button>🔍 Search</button>
        </div>

        <div class="nav-buttons">
            <button onclick="window.location.href='cart.jsp'">🛒 View Cart</button>
            <button onclick="window.location.href='adminLogin.jsp'" style="background: #007bff;">🔧 Admin Panel</button>
            <button onclick="window.location.href='orderhistory.jsp'"
                style="background: orange; color: white; padding: 10px; border: none; cursor: pointer;">
                📜 Order History
            </button>

        </div>

        <!-- User Profile Icon -->
        <div class="user-menu">
            <button class="user-icon">👤</button>
            <div class="dropdown-content">
                <p><%= loggedInUser != null ? loggedInUser : "Guest" %></p>
                <% if (loggedInUser != null) { %>
                    <a href="index.jsp">Logout</a>
                <% } else { %>
                    <a href="index.jsp">Login</a>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Books Display Section -->
    <div class="books-container">
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/bookstore", "root", "1234");
                String sql = "SELECT id, title, price, image FROM books";
                Statement stmt = conn.createStatement();
                ResultSet rs = stmt.executeQuery(sql);

                while (rs.next()) {
                    String title = rs.getString("title");
                    String price = rs.getString("price");
                    String image = rs.getString("image");
        %>
        <div class="book-box">
            <img src="<%= image %>" alt="Book Image">
            <div class="book-title"><%= title %></div>
            <div class="book-price">₹<%= price %></div>

            <button class="add-to-cart"
                onclick="window.location.href='cart.jsp?title=<%= title %>&price=<%= price %>&image=<%= image %>'">
                🛒 Add to Cart
            </button>
        </div>
        <%
                }
                rs.close();
                stmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<p style='color:red;'>Error loading books: " + e.getMessage() + "</p>");
            }
        %>
    </div>
<footer>
    <p>© <%= new java.util.GregorianCalendar().get(java.util.Calendar.YEAR) %> Online Bookstore. All rights reserved.</p>
</footer>

</body>
</html>
