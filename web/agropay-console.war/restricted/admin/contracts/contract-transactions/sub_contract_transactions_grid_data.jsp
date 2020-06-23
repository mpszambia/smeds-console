<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.RetailTransactionType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    Contract contract = (Contract) session.getAttribute(Contract.class.getName());

    System.out.println("contract.toXML() ==> " + contract.toXML());

    ServicesType contractType = contract.getContractType();
    String transactionsQuery = null;

    // define variables from incoming columnValuesArray
    Long contractId = contract.getContractId();
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus lineStatus = null;
    String deliveryType = null;
    String typeColumnName = "saleType";
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        if(contractType==ServicesType.INPUT_DISTRIBUTION||contractType==ServicesType.INPUT_SUPPLY) {
            transactionsQuery =
                    "SELECT tt.*,rti.quantity,rti.status AS lineStatus, l.locationName,u.firstName as ufirst, u.lastName as ulast, contractNumber , IFNULL(b.firstName,'-') as firstName, IFNULL(b.lastName,'') as lastName " +
                            " FROM retail_transactions tt " +
                            " JOIN retail_transaction_items rti " +
                            " ON tt.transactionId = rti.transactionId  " +
                            " LEFT JOIN  beneficiaries b " +
                            " ON b.beneficiaryId = tt.payeeId " +
                            " LEFT JOIN  users u " +
                            " ON u.userId = tt.createdBy " +
                            " LEFT JOIN  contracts s " +
                            " ON s.contractId = rti.contractId " +
                            " LEFT JOIN  locations l " +
                            " ON l.locationId = tt.locationId " +
                            " WHERE rti.contractId = '" + contractId + "'" +
                            " AND rti.transactionId = tt.transactionId ";

            typeColumnName = "saleType";
        }else if(contractType==ServicesType.COMMODITY_PURCHASING||contractType==ServicesType.COMMODITY_SUPPLY) {
            transactionsQuery =
                    "SELECT cp.terminalId, cp.qtyReceived as quantity, cp.createdBy, cp.creationTime, cp.transactionType, cp.purchaseId as transactionId, cp.valid AS lineStatus,l.locationName, cp.purchaseNumber as receiptNumber,  u.firstName as ufirst, u.lastName as ulast, contractNumber , IFNULL(b.firstName,'-') as firstName, IFNULL(b.lastName,'') as lastName " +
                            " FROM commodity_purchases cp " +
                            " LEFT JOIN  beneficiaries b " +
                            " ON b.beneficiaryId = cp.deliveredBy " +
                            " LEFT JOIN  users u " +
                            " ON u.userId = cp.createdBy " +
                            " LEFT JOIN  contracts s " +
                            " ON s.contractId = cp.contractId " +
                            " LEFT JOIN  locations l " +
                            " ON l.locationId = cp.deliveredTo " +
                            " WHERE cp.contractId = '" + contractId + "'";
            typeColumnName = "transactionType";
        }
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
        int quantity = 0;
        long transactionId, qty;
        String ulast, ufirst, first, last, saleType, receiptNumber, locationName, terminalId, contractNumber;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        RetailTransactionType retailTransactionType = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            transactionId = resultSet.getLong("transactionId");
            receiptNumber = resultSet.getString("receiptNumber");
            locationName = resultSet.getString("locationName");
            terminalId = resultSet.getString("terminalId");


            retailTransactionType = RetailTransactionType.resolve(resultSet.getString(typeColumnName));
            quantity = resultSet.getInt("quantity");
            ufirst = resultSet.getString("ufirst");
            if(ufirst==null){
                ufirst = "-";
            }
            ulast = resultSet.getString("ulast");
            if(ulast==null){
                ulast = "-";
            }
            lineStatus = GlobalTransactionStatus.resolve(resultSet.getString("lineStatus"));
            receiptDate = new DateTime(resultSet.getTimestamp("creationTime"));
            if (lineStatus == GlobalTransactionStatus.PROCESSED) {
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
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(terminalId);
            out.println("</cell>");
            out.println("<cell>");
            out.println(retailTransactionType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(quantity);
            out.println("</cell>");
            out.println("<cell>");
            out.println(ufirst + " " + ulast);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(receiptDate.toDate()));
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
