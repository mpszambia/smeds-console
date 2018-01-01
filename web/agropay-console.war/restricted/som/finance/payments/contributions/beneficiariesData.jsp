<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Aug 21, 2012
 Time: 4:22:30 PM
 To change this template use File | Settings | File Templates.
--%>
<util:noCache/>
<%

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
        count = "50";
    }

    try {

        User currentUser = (User) session.getAttribute(User.SessionAttributeName);

        connection = DatabaseConnector.getConnection();

        String beneficiariesQuery = " SELECT b.*, bmn.phoneNumber " +
                " FROM beneficiaries b, beneficiary_mobile_numbers bmn " +
                " WHERE b.beneficiaryId = bmn.beneficiaryId";
        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";

        beneficiariesQuery += " AND (b.firstName LIKE '%" + searchValue + "%'  OR b.lastName LIKE '%" + searchValue + "%' OR bmn.phoneNumber LIKE '%" + searchValue + "%' OR b.NRC LIKE '%" + searchValue + "%' ) ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + beneficiariesQuery + ") AS tbl ";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        beneficiariesQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(beneficiariesQuery);

        NumberFormat nf = new DecimalFormat("###,##0");
        NumberFormat numberFormat = new DecimalFormat("###,##0.##");

        long beneficiaryId, scheduleId;
        int state, paymentState, daysWorked;
        double unitCost, totalAmount;
        String beneficiaryName, paymentDescription, districtName, nrc, phoneNumber, stateDefinition, gender;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {

            beneficiaryId = resultSet.getLong("beneficiaryId");
            scheduleId = resultSet.getLong("scheduleId");
            beneficiaryName = resultSet.getString("beneficiaryName");
            nrc = resultSet.getString("b.nrc");
            phoneNumber = resultSet.getString("aw.phoneNumber");
            state = resultSet.getInt("aw.state");
            paymentState = resultSet.getInt("paymentState");
            paymentDescription = resultSet.getString("paymentDescription");
            gender = resultSet.getString("aw.gender");
            districtName = resultSet.getString("districtName");
            daysWorked = resultSet.getInt("aw.daysWorked");
            unitCost = resultSet.getDouble("aw.unitCost");
            totalAmount = resultSet.getDouble("aw.totalAmount");

            beneficiaryName = (beneficiaryName != null) ? StringCaseTag.title(beneficiaryName) : "";
            phoneNumber = (phoneNumber != null) ? phoneNumber : "";
            nrc = (nrc != null) ? nrc : "";

            out.println("<row id='" + beneficiaryId + "'>");

            out.println("<cell>");
            out.println(beneficiaryName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(nrc);
            out.println("</cell>");

            out.println("<cell>");
            out.println(phoneNumber);
            out.println("</cell>");

            out.println("<cell>");
            out.println(numberFormat.format(totalAmount));
            out.println("</cell>");

           /* if (currentUser.isFinancialAuthorizer()) {
                out.println("<cell>");
                out.println(stateDefinition);
                out.println("</cell>");
            }*/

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