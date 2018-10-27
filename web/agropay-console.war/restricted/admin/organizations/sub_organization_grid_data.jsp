<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="mps-util" uri="mps-util" %>
<mps-util:noCache/>
<%

    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }


    String organizationType = null;
    connection = DatabaseConnector.getConnection();
    try {
        String locationsQuery =  " SELECT * from organizations o ";

        String userConstraint = "";
        locationsQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = " SELECT COUNT(*) as cnt FROM (" + locationsQuery + ") as tbl ";
        // sqlCount += userConstraint;

        String searchValue = request.getParameter("searchValue");
        searchValue = (searchValue != null) ? searchValue.trim() : "";
        if (!searchValue.equals("")) {
            String fieldConstraint = " WHERE organizationName like '%" + searchValue + "%' OR organizationCode like '%" + searchValue + "%' ";
            locationsQuery += fieldConstraint;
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
        locationsQuery += " ORDER BY  o.organizationName ASC  ";
        //and limit statements
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationsQuery);
        System.out.println("locationsQuery = " + locationsQuery);
        System.out.println("totalCount = " + totalCount);

        String organizationId = null;
        String organizationName;
        boolean active = false;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows>");
        while (resultSet.next()) {

            organizationId = resultSet.getString("organizationId");
            organizationName = resultSet.getString("organizationName");
            organizationType = resultSet.getString("organizationType");
            active = resultSet.getBoolean("active");
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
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
            out.println(OrganizationType.resolve(organizationType).getName());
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
