<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DepositStatus" %>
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
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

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

        String depositsQuery = "SELECT slc.contributionId,slc.creationTime as statusTime, slc.depositReference, slc.remittanceId,slc.depositStatus, concat(u.firstName,' ', u.lastName) as registeredBy, slc.amount,slc.creationTime, l.locationName , b.firstName, b.lastName, b.NRC, slc.createdBy " +
                " FROM scheme_loan_contributions slc, beneficiaries b, schemes s, locations l, users u " +
                " WHERE slc.beneficiaryId = b.beneficiaryId " +
                " AND slc.schemeId = s.schemeId " +
                " AND slc.locationId = l.locationId "+
                " AND u.userId = slc.createdBy "+
                " AND slc.depositStatus IN ('"+DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_REQUESTED.getStatus()+"','"+DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_FAILURE.getStatus()+"','"+DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_SUCCESS.getStatus()+"')";
        String orderBy = " ORDER BY slc.creationTime DESC ";

     
        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        depositsQuery += " AND (b.NRC LIKE '%" + searchValue + "%' ) ";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + depositsQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        depositsQuery += orderBy;
        depositsQuery += " LIMIT " + posStart + "," + count;

        // Execute the query

        statement = connection.createStatement();
        resultSet = statement.executeQuery(depositsQuery);

        int state;
        long contributionId,remittanceId;
        String nrc,amount,firstName,lastName,locationName, createdBy,depositReference;
        DepositStatus depositStatus;

        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        Timestamp creationDate;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            contributionId = resultSet.getLong("contributionId");
            amount = resultSet.getString("amount");
            nrc = resultSet.getString("nrc");
            locationName = resultSet.getString("locationName");
            firstName = resultSet.getString("firstName");
            lastName = resultSet.getString("lastName");
            depositStatus = DepositStatus.resolve(resultSet.getString("depositStatus"));
            creationDate = resultSet.getTimestamp("slc.creationTime");
            if (depositStatus==DepositStatus.DEPOSIT_ACKNOWLEDGEMENT_SUCCESS) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + contributionId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            
            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");


            out.println("<cell>");
            out.println(firstName+" "+lastName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(amount);
            out.println("</cell>");


            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            
            out.println("<cell>");
            out.println(depositStatus.getReadableValue());
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationDate));
            out.println("</cell>");


            out.println("</row>");
        }

        out.write("</rows>");
    }
    catch (Exception ex) {
        ex.printStackTrace();
    }
    finally {

        try {
            if (resultSet != null)
                resultSet.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
            if (hbmSession != null)
                hbmSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>