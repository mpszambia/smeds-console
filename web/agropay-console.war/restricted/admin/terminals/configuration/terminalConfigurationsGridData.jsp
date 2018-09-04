<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet configurationResultSet = null, myConfigurationResult = null;
    Long terminalId = Long.valueOf(request.getParameter("terminalId"));
    String posStart = request.getParameter("posStart");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");

    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    String configQuery = null;
    try {
        configQuery = " SELECT  tc.settingId, tct.typeName,tc.configName, tx.id, tx.creationTime, u.firstName, u.lastName " +
                " FROM terminal_configuration_type tct, terminal_configurations tc, terminal_configurations_xref tx, users u  " +
                " WHERE tct.`typeId` = tc.`configTypeId` "+
                " AND tx.terminalId =  " +terminalId+
                " AND tx.settingId = tc.settingId  " +
                " AND u.userId = tx.createdBy ";



        String userConstraint = "";
        configQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCountQuery = "SELECT count(*) as cnt  FROM (" + configQuery + ") as tbl";

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            configurationResultSet = statement.executeQuery(sqlCountQuery);
            configurationResultSet.next();
            totalCount = configurationResultSet.getString("cnt");
            configurationResultSet.close();
        }
        //add order by
        configQuery += " ORDER BY typeName ASC  ";
        //and limit statements
        configQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart) + 1;
        int myConfigurationsCnt = 0;
        String configName = "", creationTime = "", typeName = "", createdBy = "";
        long contractId = 0;
        long id = 0, settingId = 0;
        String configDescription = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        boolean active;

        configurationResultSet = statement.executeQuery(configQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (configurationResultSet.next()) {
            typeName = configurationResultSet.getString("typeName");
            configName = configurationResultSet.getString("configName");
            settingId = configurationResultSet.getLong("settingId");
            img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            createdBy = configurationResultSet.getString("u.firstName");
            createdBy = createdBy + " " + configurationResultSet.getString("u.lastName");
            creationTime = dateFormat.format(configurationResultSet.getTimestamp("tx.creationTime"));

            out.println("<row id='" + settingId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(typeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(configName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(createdBy);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("</row>");
            number++;
        }

        out.write("</rows>");
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (configurationResultSet != null) {
                configurationResultSet.close();
            }

            if (myConfigurationResult != null) {
                myConfigurationResult.close();
            }

            if (statement != null)
                statement.close();

            if (connection != null)
                connection.close();

        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }

    }


%>
