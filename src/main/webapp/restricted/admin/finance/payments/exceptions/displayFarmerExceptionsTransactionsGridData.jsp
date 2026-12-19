<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.mps.util.strings.CharacterMasker" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    PreparedStatement customerPreparedStatement = null;
    PreparedStatement beneficiaryPreparedStatement = null;
    PreparedStatement preparedStatement = null;

    ResultSet customerResultSet = null;
    String customerQuery = "SELECT sc.firstName, sc.lastName FROM store_customers_xref scx INNER JOIN beneficiaries sc ON sc.beneficiaryId = scx.farmerId WHERE scx.customerId = ? ";
    String beneficiaryQuery = "Select firstName,lastName from beneficiaries where beneficiaryId = ? ";
    String totalQuery = "select sum(tt.transactionTotal) from retail_transactions tt where payeeId = ? and tt.type = ? ";
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray

    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    CharacterMasker characterMasker = new CharacterMasker();

    String farmerId = request.getParameter("farmerId");
    String schemeId = request.getParameter("schemeId");

    schemeId = "6";


    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    GlobalTransactionStatus currentStatus = null;
    String deliveryType = null;
    connection = DatabaseConnector.getConnection();

    try {


        customerPreparedStatement = connection.prepareStatement(customerQuery);
        beneficiaryPreparedStatement = connection.prepareStatement(beneficiaryQuery);
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");

        String transactionsQuery = "SELECT tt.payeeId,tt.status, tt.receiptNumber, tt.`terminalId`,s.creditAmount, tt.`transactionId`,s.schemeName, tt.transactionTotal AS expenditure, o.`organizationName`, l.`locationName`, tt.`creationTime`" +
                " FROM retail_transactions tt, terminals t , organizations o , locations l, schemes s " +
                " WHERE  tt.`schemeId` = "+schemeId+
                " AND tt.`terminalId` = t.`imei`" +
                " AND tt.`locationId` = l.`locationId` " +
                " AND tt.schemeId = s.schemeId " +
                " AND o.`organizationId` = l.`parentOrganizationId` " +
                " AND tt.`payeeId` = " +farmerId +
                " ORDER BY creationTime ASC ";

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt " +
                " from (" + transactionsQuery + ") as tbl ";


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
        //and limit statements
        transactionsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(transactionsQuery);
        double transactionTotal = 0;
        double schemeCredit = 0;
        long payeeId, id;
        String terminalId, creationTime, organizationName = null,first=null,last=null, expenditure = null, card, receiptNumber, locationName, schemeName;
        DateTime receiptDate;
        int checked = 0;
        String contextPath = application.getContextPath();
        Boolean active = false;
        String img = null;
        GlobalTransactionStatus globalTransactionStatus = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            payeeId = resultSet.getLong("payeeId");
            beneficiaryPreparedStatement.setLong(1, payeeId);
            customerResultSet = beneficiaryPreparedStatement.executeQuery();
            while (customerResultSet.next()) {
                //the payeeId is not a beneficiary, but a web customer
                first = customerResultSet.getString("firstName");
                last = customerResultSet.getString("lastName");
            }


            id = resultSet.getLong("transactionId");

            organizationName = resultSet.getString("organizationName");
            receiptNumber = resultSet.getString("receiptNumber");
            terminalId = resultSet.getString("terminalId");
            locationName = resultSet.getString("locationName");
            globalTransactionStatus = GlobalTransactionStatus.resolve(resultSet.getString("status"));
            schemeName = resultSet.getString("schemeName");
            transactionTotal =  resultSet.getDouble("expenditure");
            schemeCredit =  resultSet.getDouble("creditAmount");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));
            if (globalTransactionStatus == GlobalTransactionStatus.PENDING) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else if(globalTransactionStatus == GlobalTransactionStatus.VOIDED) {
                img = contextPath + "/images/icons/delete.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            if(globalTransactionStatus==GlobalTransactionStatus.PENDING){
                checked = 0;
            }else{
                checked = 1;
            }

            out.println("<row id='" + id + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(first+" "+last);
            out.println("</cell>");



            out.println("<cell>");
            out.println(receiptNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(globalTransactionStatus.getReadableValue());
            out.println("</cell>");


            out.println("<cell>");
            out.println(transactionTotal);
            out.println("</cell>");

            out.println("<cell>");
            out.println(schemeCredit);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(creationTime);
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
            if (customerPreparedStatement != null) {
                customerPreparedStatement.close();
            }


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
