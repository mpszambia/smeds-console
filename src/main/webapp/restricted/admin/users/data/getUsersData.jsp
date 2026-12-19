<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");

    Connection connection = DatabaseConnector.getConnection();
    // define variables from incoming values
    String filterValue = "";
    String filterQuery = "";
    boolean filterData = false;
    if (request.getParameter("filterValue") != null) {
        filterValue = request.getParameter("filterValue");
        if (filterValue.length() > 0) {
            filterQuery = " and (lastName LIKE '%" + filterValue + "%' " +
                    " OR firstName LIKE '%" + filterValue + "%' " +
                    " OR username LIKE '%" + filterValue + "%' OR organizationName LIKE '%"+filterValue+"%') ";
            filterData = true;
        }
    }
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
        count = "500";
    }

    Statement statement = null;
    ResultSet resultSet = null;
    Session hbSession = null;

    String userQuery = "select o.organizationName, u.userId,u.roleId, r.roleName, u.firstName, u.lastName,u.username, u.accountEnabled  " +
            " from users u  " +
            " left join roles r on r.roleId = u.roleId " +
            " left join organizations o on o.organizationId = u.organizationId " +
            " where u.userId != 0 and u.firstName <> 'SYSTEM'  ";


    if (filterData) {
        userQuery = userQuery + filterQuery;
    }

    ResultSet rs = null;
    PreparedStatement count_statement = null;
    try {
        long totalCount = 0;
        if (posStart.equals("0")) {
            String sqlCount = "Select count(*) as cnt from (" + userQuery + ") as tbl";
            count_statement = connection.prepareStatement(sqlCount);
            rs = count_statement.executeQuery();
            rs.next();
            totalCount = rs.getLong("cnt");
            rs.close();
        }

        userQuery = userQuery + " order by organizationName,lastName,firstname";
        // Execute the query
        statement = connection.createStatement();

        resultSet = statement.executeQuery(userQuery);

        long userId = 0;
        String status = "";
        String organization = "";
        String firstName = "";
        String lastName = "";
        String userName = "";
        String roleName = "";
        boolean isActive = false;
        String contextPath = application.getContextPath();
        String img = null;
        Long roleId = Long.valueOf(-1);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        if (totalCount > 0) {
            while (resultSet.next()) {


                userId = resultSet.getLong("u.userId");
                organization = resultSet.getString("o.organizationName");
                firstName = resultSet.getString("u.firstName");
                lastName = resultSet.getString("u.lastName");
                userName = resultSet.getString("u.username");
                roleName = resultSet.getString("r.roleName");
                isActive = resultSet.getBoolean("u.accountEnabled");
                roleId = resultSet.getLong("u.roleId");

                if (isActive) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                }

                firstName = (firstName == null) ? "" : firstName;
                lastName = (lastName == null) ? "" : lastName;
                String name = firstName + " " + lastName;
                userName = (userName == null || userName.length() < 1) ? "-" : userName;
                roleName = (roleName == null || roleName.length() < 1) ? "-" : roleName;
                status = isActive ? "Active" : "Inactive";
                out.println("<row id='" + userId + "'>");
                out.println("<cell>");
                out.println(img);
                out.println("</cell>");
                out.println("<cell>");
                out.println(organization);
                out.println("</cell>");
                out.println("<cell>");
                out.println(name);
                out.println("</cell>");
                out.println("<cell>");
                out.println(userName);
                out.println("</cell>");
                out.println("<cell>");
                out.println(roleName);
                out.println("</cell>");
                out.println("</row>");
            }
        } else {
            out.println("<row id='" + userId + "'>");
            out.println("<cell>");
            out.println("<![CDATA[<center>&nbsp;<i>No users found for '" + filterValue + "'.</i></center>]]>");
            out.println("</cell>");
            out.println("</row>");
        }
        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();

    } finally {

        try {
            if (rs != null)
                rs.close();
            if (statement != null)
                statement.close();
            if (connection != null)
                connection.close();
            if (hbSession != null)
                hbSession.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
