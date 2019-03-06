<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    User user = (User) session.getAttribute(User.SessionAttributeName);
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Long schemeId = scheme.getSchemeId();

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "5000";
    }
    connection = DatabaseConnector.getConnection();
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/YYY HH:mm");
        String biometricsQuery = "";
        biometricsQuery = "SELECT DISTINCT(b.`NRC`), bc.cardId, bc.`cardNumber`, b.`firstName`,b.`lastName`,bc.creationTime, bc.`storageType`,t.townId, t.`townName` " +
                " FROM beneficiary_cards bc, beneficiaries b, scheme_farmers sf, towns t " +
                " WHERE b.`beneficiaryId` = bc.`beneficiaryId` " +
                " AND sf.`farmerId` = b.`beneficiaryId` " +
                " AND t.`townId` = b.`town` " +
                " AND sf.`schemeId` = "+schemeId;


        String fieldValue = request.getParameter("searchValue");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND ( NRC like '%"+fieldValue+"%' OR lastName like '%" + fieldValue + "%' OR firstName like '%"+fieldValue+"%' )";
            biometricsQuery += fieldConstraint;
        }

        biometricsQuery +=   " ORDER BY townName ";

        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + biometricsQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }

        biometricsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        //and limit statements

        resultSet = statement.executeQuery(biometricsQuery);
        long cardId,farmers,townId;
        String storageType, schemeName, nrc, cardNumber, creationTime,townName,lastName,firstName;
        schemeName = scheme.getSchemeName();
        String contextPath = application.getContextPath();
        Boolean remitted = false;
        int submissions = 0;
        double amount = 0;
        DepositStatus depositStatus = null;
        int farmerCount = 0;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        //out.println("<rows>");
        while (resultSet.next()) {
            cardId = resultSet.getLong("cardId");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            nrc = resultSet.getString("NRC");
            cardNumber = resultSet.getString("cardNumber");
            storageType = resultSet.getString("storageType");
            townName = resultSet.getString("townName");
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));

            out.println("<row id='" + cardId + "'>");
            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");
            out.println("<cell>");
            out.println(cardNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(storageType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(townName);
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


        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
