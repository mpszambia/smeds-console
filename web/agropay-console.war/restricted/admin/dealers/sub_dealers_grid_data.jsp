<%@ taglib prefix="util" uri="mps-util" %>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.enums.GlobalTransactionStatus" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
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
        count = "100";
    }

    try {

        connection = DatabaseConnector.getConnection();

        String agroDealersQuery = " SELECT o.organizationId, o.organizationName,o.active, o.creationTime, o.`locationId`, l.locationName, t.`townName`  " +
                " FROM organizations o  " +
                " LEFT JOIN locations l ON o.`organizationId` = l.`parentOrganizationId` " +
                " LEFT JOIN towns t ON t.`townId` = l.`townId`" +
                " where o.organizationType =  '"+ OrganizationType.AGRO_DEALER.getType()+"' ";


        String searchValue = request.getParameter("searchValue");
        System.out.println("searchValue ==> " + searchValue);
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if(searchValue.length()>0) {
            agroDealersQuery += " AND ( organizationName LIKE '%" + searchValue + "%' ) ";
        }
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + agroDealersQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        agroDealersQuery += " ORDER BY organizationName ASC  ";

        agroDealersQuery += " LIMIT " + posStart + "," + count;
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(agroDealersQuery);


        long organizationId;
        String organizationName;
        String townName;
        String locationName;
        GlobalTransactionStatus status;
        Timestamp creationTime;
        boolean active = false;

        NumberFormat numberFormat = new DecimalFormat("###,##0.##");
        SimpleDateFormat sdf = new SimpleDateFormat("dd MMM, yyyy HH:mm");
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            organizationId = resultSet.getLong("organizationId");
            organizationName = resultSet.getString("organizationName");
            locationName = resultSet.getString("locationName");
            active = resultSet.getBoolean("active");
            if(locationName==null){
                locationName = "-";
            }
            townName = resultSet.getString("townName");
            if(townName==null){
                townName = "-";
            }
            creationTime = resultSet.getTimestamp("creationTime");
            if(active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + organizationId + "'>");

            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(townName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(sdf.format(creationTime));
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