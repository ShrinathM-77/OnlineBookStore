<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.ArrayList, java.util.HashMap, java.util.List" %>

<%
    List<HashMap<String, String>> cart = (List<HashMap<String, String>>) session.getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<>();
        session.setAttribute("cart", cart);
    }

    String title = request.getParameter("title");
    String price = request.getParameter("price");
    String image = request.getParameter("image");

    if (title != null && price != null && image != null) {
        boolean exists = false;
        for (HashMap<String, String> item : cart) {
            if (item.get("title").equals(title)) {
                int quantity = Integer.parseInt(item.get("quantity"));
                item.put("quantity", String.valueOf(quantity + 1));
                exists = true;
                break;
            }
        }
        if (!exists) {
            HashMap<String, String> item = new HashMap<>();
            item.put("title", title);
            item.put("price", price);
            item.put("image", image);
            item.put("quantity", "1");
            cart.add(item);
        }
        response.sendRedirect("cart.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shopping Cart</title>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

    <style>
        /* Background Image from the Internet */
        body {
            font-family: Arial, sans-serif;
            background: url('https://thumbs.dreamstime.com/b/white-blue-background-ready-print-design-post-backdrop-web-banner-square-you-can-use-any-220571567.jpg') no-repeat center center/cover;
            margin: 0;
            padding: 0;
            backdrop-filter: blur(5px);
        }

        .container {
            max-width: 600px;
            margin: 40px auto;
            padding: 20px;
            background: rgba(255, 255, 255, 0.9); /* Semi-transparent white */
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            border-radius: 8px;
        }

        h1 {
            text-align: center;
            color: #333;
        }

        .continue-shopping {
            display: inline-block;
            text-decoration: none;
            color: #007BFF;
            font-weight: bold;
            margin-bottom: 20px;
        }

        .continue-shopping:hover {
            text-decoration: underline;
        }

        .cart-list {
            border-top: 2px solid #ddd;
            margin-top: 10px;
        }

        .cart-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px;
            border-bottom: 1px solid #ddd;
        }

        .cart-item img {
            width: 60px;
            height: 90px;
            border-radius: 5px;
            margin-right: 15px;
        }

        .cart-item span {
            font-size: 18px;
        }

        .buy-now {
            display: block;
            width: 100%;
            padding: 12px;
            background: green;
            color: white;
            font-size: 18px;
            border: none;
            cursor: pointer;
            border-radius: 5px;
            text-align: center;
            margin-top: 20px;
        }

        .buy-now:hover {
            background: darkgreen;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Shopping Cart</h1>
        <a href="index.jsp" class="continue-shopping">⬅ Continue Shopping</a>
        <div class="cart-list">
            <% for (HashMap<String, String> item : cart) { %>
                <div class="cart-item">
                    <img src="<%= item.get("image") %>" alt="<%= item.get("title") %>">
                    <span><strong><%= item.get("title") %></strong> - ₹<%= item.get("price") %></span>
                </div>
            <% } %>
        </div>
        <button class="buy-now" onclick="showLoginPopup()">Buy Now</button>
    </div>

    <script>
        function showLoginPopup() {
            Swal.fire({
                title: 'Login Required',
                text: "Please login to proceed with checkout.",
                icon: 'info',
                showCancelButton: true,
                confirmButtonText: 'Login',
                cancelButtonText: 'Create New Account',
                showDenyButton: true,
                denyButtonText: 'Cancel'
            }).then((result) => {
                if (result.isConfirmed) {
                    window.location.href = "login.jsp";
                } else if (result.isDismissed) {
                    window.location.href = "register.jsp";
                }
            });
        }
    </script>
</body>
</html>
