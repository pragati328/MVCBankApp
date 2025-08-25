<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.aurionpro.Model.User" %>
<%
    User user = (User) session.getAttribute("user"); 
    if(user == null) {
        response.sendRedirect(request.getContextPath() + "/View/Login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Transfer Money</title>
    <link rel="stylesheet" type="text/css" href="<%=request.getContextPath()%>/CSS/transfer.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <style>
        .success { color: green; font-weight: bold; }
        .error { color: red; font-weight: bold; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Transfer Money</h1>
        <p>Welcome, <%= user.getName() %>!</p>
        <h3>Balance: ₹<span id="balance"><%= user.getBalance() %></span></h3>

        <div id="message"></div>

        <form id="transactionForm">
            <label for="type">Transaction Type:</label>
            <select name="type" id="type" required onchange="showFields(this.value)">
                <option value="">Select</option>
                <option value="DEPOSIT">Deposit</option>
                <option value="WITHDRAWAL">Withdrawal</option>
                <option value="TRANSFER">Transfer</option>
            </select><br><br>

            <div id="transferFields" style="display:none;">
                <label for="toAccount">Recipient Account No:</label>
                <input type="text" id="toAccount" name="toAccount" placeholder="Enter Account No"><br><br>
                <label for="ifsc">IFSC Code:</label>
                <input type="text" id="ifsc" name="ifsc" placeholder="Enter IFSC Code"><br><br>
            </div>

            <label for="amount">Amount:</label>
            <input type="number" id="amount" name="amount" placeholder="Enter amount" required><br><br>

            <label for="pin">Enter PIN:</label>
            <input type="password" id="pin" name="pin" placeholder="Enter PIN" required><br><br>

            <button type="button" onclick="submitTransaction()">Submit</button>
        </form>
    </div>

    <script>
        function showFields(type){
            document.getElementById('transferFields').style.display = 
                type === 'TRANSFER' ? 'block' : 'none';
        }

        function submitTransaction() {
            let formData = $("#transactionForm").serialize();

            $.ajax({
                url: "<%=request.getContextPath()%>/transaction",
                type: "POST",
                data: formData,
                dataType: "json", // ✅ ensures response is parsed automatically
                success: function(res){
                    let msgDiv = $("#message");
                    if(res.status === "success"){
                        msgDiv.html('<p class="success">' + res.message + '</p>');
                        $("#balance").text(res.balance);
                    } else {
                        msgDiv.html('<p class="error">' + res.message + '</p>');
                    }
                },
                error: function(){
                    $("#message").html('<p class="error">Transaction failed due to server error.</p>');
                }
            });
        }
    </script>
</body>
</html>
