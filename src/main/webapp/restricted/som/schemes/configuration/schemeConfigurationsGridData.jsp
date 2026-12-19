<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement myConfigurationPreparedStatement = null;
    ResultSet configurationResultSet = null, myConfigurationResult = null;
    Long schemeId = scheme.getSchemeId();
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
        configQuery = "SELECT * FROM scheme_configurations tc";

        String myConfigurationsQuery = " SELECT COUNT(*) as myConfigurationsCnt, tx.id, tx.creationTime, u.firstName, u.lastName " +
                " FROM scheme_configurations_xref tx, users u " +
                " WHERE tx.schemeId = ? AND tx.configId = ? and u.userId = tx.createdBy ";


        String userConstraint = "";
        configQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCountQuery = "SELECT count(*) as cnt  FROM (" + configQuery + ") as tbl";

        /*query for number of linkages that the SME retailer is providing to an organization*/
        myConfigurationPreparedStatement = connection.prepareStatement(myConfigurationsQuery);


        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            configurationResultSet = statement.executeQuery(sqlCountQuery);
            configurationResultSet.next();
            totalCount = configurationResultSet.getString("cnt");
            configurationResultSet.close();
        }
        //add order by
        configQuery += " ORDER BY configId ASC  ";
        //and limit statements
        configQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart) + 1;
        int myConfigurationsCnt = 0;
        String configValue = "", configName = "", creationTime = "", contractNumber = "", createdBy = "";
        long contractId = 0;
        long id = 0, configId = 0;
        String configDescription = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        boolean active;

        configurationResultSet = statement.executeQuery(configQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (configurationResultSet.next()) {
            configName = configurationResultSet.getString("configName");
            configDescription = configurationResultSet.getString("configDescription");
            configId = configurationResultSet.getLong("configId");
            configValue = configurationResultSet.getString("configValue");
            myConfigurationPreparedStatement.setLong(1, schemeId);
            myConfigurationPreparedStatement.setLong(2, configId);
            myConfigurationResult = myConfigurationPreparedStatement.executeQuery();
            while (myConfigurationResult.next()) {
                myConfigurationsCnt = myConfigurationResult.getInt("myConfigurationsCnt");
                if (myConfigurationsCnt > 0) {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                    checked = 1;
                    createdBy = myConfigurationResult.getString("u.firstName");
                    createdBy = createdBy + " " + myConfigurationResult.getString("u.lastName");
                    creationTime = dateFormat.format(myConfigurationResult.getTimestamp("tx.creationTime"));
                } else {
                    img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                    checked = 0;
                    createdBy = "-";
                    creationTime = "-";
                }
            }


            out.println("<row id='" + configId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(configName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(configValue);
            out.println("</cell>");
            out.println("<cell>" + checked + "</cell>");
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

            if (myConfigurationPreparedStatement != null)
                myConfigurationPreparedStatement.close();

            if (connection != null)
                connection.close();

        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }

    }


%>
