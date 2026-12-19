<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 3:00:33 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    String schemeId =  request.getParameter("schemeId");

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "80";
    }

    try {

        connection = DatabaseConnector.getConnection();

        String voucherQuery = " SELECT DISTINCT(rti.`payeeId`) AS farmerId, s.`schemeName`,b.`firstName`,b.`lastName`, CONCAT(b.`firstName`, ' ', b.`lastName`) AS farmerNames, b.nrc, SUM(rti.`transactionTotal`) AS totalspend, s.`creditAmount` AS spendLimit " +
                " FROM retail_transactions rti " +
                " LEFT JOIN  beneficiaries b ON rti.`payeeId` = b.`beneficiaryId` " +
                " LEFT JOIN schemes s ON s.`schemeId` = rti.`schemeId` " +
                " WHERE s.`schemeId` = " +schemeId+
                " GROUP BY farmerId " +
                " HAVING totalspend > spendLimit " ;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            voucherQuery += " AND ( firstName LIKE '%" + searchValue + "%' OR lastName LIKE '%"+searchValue+"%' OR NRC LIKE '%"+searchValue+"%'  ) ";
        }
        voucherQuery +=  " ORDER BY farmerNames ASC  ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + voucherQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }


        //voucherQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(voucherQuery);

        int tranx;
        long organizationId,farmerId;
        String schemeName,farmerNames,nrc;
        GlobalTransactionStatus paymentStatus = null;
        double totalspend = 0;
        double spendLimit = 0;
        double excess = 0;

        NumberFormat numberFormat = new DecimalFormat("###,##0.00");
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/YYYY");
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        //out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        out.println("<rows>");
        while (resultSet.next()) {
            farmerId = resultSet.getLong("farmerId");
            nrc = resultSet.getString("nrc");
            schemeName = resultSet.getString("schemeName");
            farmerNames = resultSet.getString("farmerNames");
            totalspend = resultSet.getDouble("totalspend");
            spendLimit = resultSet.getDouble("spendLimit");
            excess = totalspend - spendLimit;

            out.println("<row id='" + farmerId + "'>");

            out.println("<cell>");
            out.println(farmerNames);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(totalspend);
            out.println("</cell>");

            out.println("<cell>");
            out.println(spendLimit);
            out.println("</cell>");

            out.println("<cell>");
            out.println(excess);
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