<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.SavingsAccountTransactions" %>
<%@ page import="com.ads.agropay.agrofin.connector.core.dto.transactions.savings.Transaction" %>
<%@ page import="com.ads.agropay.agrofin.connector.util.io.DateHelper" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Long farmerId = Long.valueOf(request.getParameter("farmerId"));

    SavingsAccountTransactions savingsAccountTransactions = (SavingsAccountTransactions) session.getAttribute("farmerTransactions");
    List<Transaction> transactions = new ArrayList<>();
    if(savingsAccountTransactions!=null) {
        transactions = savingsAccountTransactions.getTransactions();
    }

    Connection connection = null;
    Statement statement = null;
    PreparedStatement schemeFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy ");
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    String currencyCode = null;
    try {


        String accountNumber, narration = "", transactionType;
        long transactionId;
        boolean reversed = false;
        double amount = 0;
        double balance = 0;
        int totalCount = transactions.size();
        int farmerCnt = 0, capacity, minimum, maximum;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows>");


        for (Transaction transaction : transactions) {

            transactionId = transaction.getId();
            accountNumber = transaction.getAccountNo();
            reversed = transaction.getReversed();
            currencyCode = transaction.getCurrency().getCode();
            amount = transaction.getAmount();
            balance = transaction.getRunningBalance();
            transactionType = transaction.getTransactionType().getWithdrawal() ? "Withdrawal" : "Deposit";
            creationTime = new Timestamp(DateHelper.toDate(transaction.getDate()).getTime());

            if (!reversed) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + transactionId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(accountNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(transactionType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(currencyCode+" " + CurrencyFormatter.format(amount, false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(currencyCode+" " + CurrencyFormatter.format(balance, false));
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("<cell>");
            out.println(narration);
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {



    }


%>
