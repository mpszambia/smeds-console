<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.TransactionPlatform" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="com.mps.util.strings.CharacterMasker" %>
<%@ page import="org.apache.commons.lang3.StringUtils" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Objects" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    PreparedStatement preparedStatement = null;
    PreparedStatement customerPreparedStatement = null;
    PreparedStatement beneficiaryPreparedStatement = null;
    ResultSet customerResultSet = null;
    String customerQuery = "SELECT sc.firstName, sc.lastName FROM store_customers_xref scx INNER JOIN beneficiaries sc ON sc.beneficiaryId = scx.farmerId WHERE scx.customerId = ? ";
    String beneficiaryQuery = "Select firstName,lastName,nrc from beneficiaries where beneficiaryId = ? ";
    ResultSet resultSet = null;
    ResultSet expenditureResultSet = null;

    // define variables from incoming columnValuesArray

    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    CharacterMasker characterMasker = new CharacterMasker();

    String status = request.getParameter("status");
    String type = request.getParameter("type");
    String organizationId = request.getParameter("organizationId");


    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();

    try {


        String farmerExpenditureQuery = "SELECT  (s.creditAmount - SUM(rt.transactionTotal)) as expenditure " +
                "  FROM retail_transactions rt, schemes s " +
                " WHERE rt.payeeId = ? " +
                " AND rt.schemeId = ? "+
                " AND rt.schemeId = s.schemeId ";
        preparedStatement = connection.prepareStatement(farmerExpenditureQuery);

        customerPreparedStatement = connection.prepareStatement(customerQuery);
        beneficiaryPreparedStatement = connection.prepareStatement(beneficiaryQuery);
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String transactionsQuery =
                "SELECT tt.*, o.organizationName, l.locationName,u.firstName as cashierFirst, u.lastName as cashierLast, IFNULL(s.schemeName,'-') as schemeName " +
                        " FROM retail_transactions tt " +
                        " LEFT JOIN  users u " +
                        " ON u.userId = tt.createdBy " +
                        " LEFT JOIN  schemes s " +
                        " ON s.schemeId = tt.schemeId " +
                        " LEFT JOIN  locations l " +
                        " ON l.locationId = tt.locationId " +
                        " LEFT JOIN  organizations o " +
                        " ON o.organizationId = l.parentOrganizationId " +
                        " WHERE tt.saleType = '" + type + "'"+
                        " AND o.organizationId = "+organizationId+
                        " AND tt.status = '"+status+"'";

        String userConstraint = "";
        transactionsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from (" + transactionsQuery + ") as tbl ";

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
        double expenditure = 0;
        long transactionId, schemeId, payeeId;
        String cashierLast, cashierFirst, first = null,nrc=null, last = null, card, receiptNumber, locationName, terminalId, schemeName;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        GlobalTransactionStatus globalTransactionStatus = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            payeeId = resultSet.getLong("payeeId");
            schemeId = resultSet.getLong("schemeId");

            preparedStatement.setLong(1,payeeId);
            preparedStatement.setLong(2,schemeId);
            expenditureResultSet =  preparedStatement.executeQuery();
            while(expenditureResultSet.next()){
                expenditure = expenditureResultSet.getDouble("expenditure");
                expenditureResultSet.close();
                break;
            }

            transactionId = resultSet.getLong("transactionId");

            receiptNumber = resultSet.getString("receiptNumber");
            locationName = resultSet.getString("locationName");
            terminalId = resultSet.getString("terminalId");
            card = resultSet.getString("account");
            if (terminalId.contains(TransactionPlatform.STORE.getType())) {
                customerPreparedStatement.setLong(1, payeeId);
                customerResultSet = customerPreparedStatement.executeQuery();
                while (customerResultSet.next()) {
                    //the payeeId is not a beneficiary, but a web customer
                    first = customerResultSet.getString("firstName");
                    last = customerResultSet.getString("lastName");
                    nrc = customerResultSet.getString("nrc");
                    customerResultSet.close();
                    break;
                }
                terminalId = TransactionPlatform.STORE.getReadableValue();
                card = StringUtils.leftPad(card, 5, "0");
                locationName = "Online Store";
            } else {

                beneficiaryPreparedStatement.setLong(1, payeeId);
                customerResultSet = beneficiaryPreparedStatement.executeQuery();
                while (customerResultSet.next()) {
                    //the payeeId is not a beneficiary, but a web customer
                    first = customerResultSet.getString("firstName");
                    last = customerResultSet.getString("lastName");
                    nrc = customerResultSet.getString("nrc");
                }
                if (!Objects.equals(card, "UNKNOWN")) {
                    card = characterMasker.maskString(4, card, 4, '*');
                }
            }

            schemeName = resultSet.getString("schemeName");
            transactionTotal = resultSet.getDouble("transactionTotal");
            cashierFirst = resultSet.getString("cashierFirst");
            cashierLast = resultSet.getString("cashierLast");
            globalTransactionStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            currentStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));
            int checked = 0;
            if (globalTransactionStatus == GlobalTransactionStatus.PROCESSED) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else if(globalTransactionStatus == GlobalTransactionStatus.OPEN){
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/orange.gif";
            }else{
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
            out.println("K"+CurrencyFormatter.format(transactionTotal, true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(expenditure);
            out.println("</cell>");

            if (retailTransactionType == RetailTransactionType.E_MONEY) {
                out.println("<cell>");
                out.println(first + " " + last+" | "+nrc);
                out.println("</cell>");
                out.println("<cell>");
                out.println(card);
                out.println("</cell>");
            }else if (retailTransactionType == RetailTransactionType.SCHEME) {

                out.println("<cell>");
                out.println(first + " " + last);
                out.println("</cell>");
                out.println("<cell>");
                out.println(nrc);
                out.println("</cell>");
                out.println("<cell>");
                out.println(schemeName);
                out.println("</cell>");

            }

            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
            out.println("</cell>");
            out.println("<cell>" + checked + "</cell>");
            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }
            if (expenditureResultSet != null) {
                expenditureResultSet.close();
            }
            if (statement != null) {
                statement.close();
            }
            if (connection != null) {
                connection.close();
            }
            if (customerResultSet != null) {
                customerResultSet.close();
            }
            if (customerPreparedStatement != null) {
                customerPreparedStatement.close();
            }
            if (preparedStatement != null) {
                preparedStatement.close();
            }


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
