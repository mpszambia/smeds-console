<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.CharacterMasker" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Objects" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    CharacterMasker characterMasker = new CharacterMasker();

    String type = request.getParameter("type");
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery =
                "SELECT tt.*, l.locationName,u.firstName as ufirst, u.lastName as ulast, IFNULL(s.schemeName,'-') as schemeName , IFNULL(b.firstName,'-') as firstName, IFNULL(b.lastName,'') as lastName " +
                        " FROM retail_transactions tt " +
                        " LEFT JOIN  beneficiaries b " +
                        " ON b.beneficiaryId = tt.payeeId " +
                        " LEFT JOIN  users u " +
                        " ON u.userId = tt.createdBy " +
                        " LEFT JOIN  schemes s " +
                        " ON s.schemeId = tt.schemeId " +
                        " LEFT JOIN  locations l " +
                        " ON l.locationId = tt.locationId "+
                        " WHERE tt.saleType = '"+ type+"'";
        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from ("+transactionsQuery+") as tbl ";

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND receiptNumber like '%" + fieldValue + "%' ";
            transactionsQuery += fieldConstraint;
            sqlCount += fieldConstraint;
        }


        RetailTransactionType retailTransactionType = RetailTransactionType.resolve(type);

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        transactionsQuery += " ORDER BY transactionId DESC  ";
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(transactionsQuery);
        double transactionTotal = 0;
        long transactionId, qty;
        String ulast,ufirst,first, last,card, receiptNumber, locationName, terminalId, schemeName;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        GlobalTransactionStatus status = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            transactionId = resultSet.getLong("transactionId");
            receiptNumber = resultSet.getString("receiptNumber");
            locationName = resultSet.getString("locationName");
            terminalId = resultSet.getString("terminalId");


            schemeName = resultSet.getString("schemeName");
            first = resultSet.getString("firstName");
            last = resultSet.getString("lastName");
            card = resultSet.getString("account");
            if(!Objects.equals(card, "UNKNOWN")){
                card = characterMasker.maskString(4,card,4,'*');
            }

            transactionTotal = resultSet.getDouble("transactionTotal");
            ufirst = resultSet.getString("ufirst");
            ulast = resultSet.getString("ulast");
            status = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            currentStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));
            if (status == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + transactionId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(receiptNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(terminalId);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(retailTransactionType.getReadableValue());
            out.println("</cell>");


            if(retailTransactionType==RetailTransactionType.E_MONEY){
                out.println("<cell>");
                out.println(first+" "+last);
                out.println("</cell>");
                out.println("<cell>");
                out.println(card);
                out.println("</cell>");
            }

            if(retailTransactionType==RetailTransactionType.SCHEME_LOAN){
                out.println("<cell>");
                out.println(schemeName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(first+" "+last);
                out.println("</cell>");
            }
            out.println("<cell>");
            out.println(CurrencyFormatter.format(transactionTotal,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(ufirst+" "+ulast);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
            out.println("</cell>");
            out.println("<cell>");
            out.println(currentStatus.getReadableValue());
            out.println("</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
