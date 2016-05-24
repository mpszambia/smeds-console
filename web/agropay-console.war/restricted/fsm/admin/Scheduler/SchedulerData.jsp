<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Dec 9, 2010
  Time: 2:30:44 AM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.mps.transfers.security.web.business.SecurityHibernateUtil" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%
    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    Session hbnSession = SecurityHibernateUtil.getSessionFactory().openSession();
    Connection connection = hbnSession.connection();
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
        String scheduledTaskQuery = "SELECT scheduleId,taskId,taskName,taskType,active FROM scheduled_tasks ";
        String orderBy = " ORDER BY scheduleId DESC ";


        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            String sqlCount = "SELECT COUNT(*) AS cnt FROM (" + scheduledTaskQuery + ") AS tbl";
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        } else {
            totalCount = "";
        }

        scheduledTaskQuery += orderBy;
        scheduledTaskQuery += " LIMIT " + posStart + "," + count;

        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(scheduledTaskQuery);

        long scheduleId = 0;
        long taskId = 0;
        String taskName = "";
        String taskType = "";
        Boolean active = false;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {

            scheduleId = resultSet.getLong("scheduleId");
            taskId = resultSet.getLong("taskId");
            taskName = resultSet.getString("taskName");
            taskType = resultSet.getString("taskType");
            active = resultSet.getBoolean("active");

            out.println("<row id='" + scheduleId + "'>");

            out.println("<cell>");
            out.println("<![CDATA[<b>" + taskName + "</b>" +
                    "<br/>Type: " + taskType +
                    "<br/>Active: " + active + "]]>");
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
            if (hbnSession != null)
                hbnSession.close();
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }

%>