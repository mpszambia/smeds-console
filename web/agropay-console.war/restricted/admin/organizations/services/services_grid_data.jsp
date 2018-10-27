<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesTypeUOM" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    double unitPrice = 0;
    Long myId = Long.valueOf(request.getParameter("organizationId"));
    String posStart = request.getParameter("posStart");

    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String servicesQuery = " SELECT * FROM services s " +
                " WHERE s.`serviceProviderId` = "+myId;
        String userConstraint = "";
        servicesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(*) as cnt  FROM (" + servicesQuery + ") as tbl";


        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        servicesQuery += " ORDER BY serviceName ASC  ";
        //and limit statements
        servicesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(servicesQuery);
        int number = Integer.parseInt(posStart) + 1;
        int businessLinkCnt = 0, contractCnt = 0, myLinkageCnt = 0;
        String serviceName, creationTime;
        long serviceId = 0;
        boolean inCatalog = false;
        ServicesType type = null;
        ServicesTypeUOM typeUOM = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        while (resultSet.next()) {
            serviceId = resultSet.getLong("serviceId");
            serviceName = resultSet.getString("serviceName");
            unitPrice = resultSet.getDouble("unitPrice");
            inCatalog = resultSet.getBoolean("inCatalog");
            type = ServicesType.resolve(resultSet.getString("servicesType"));
            typeUOM = ServicesTypeUOM.resolve(resultSet.getString("uom"));
            creationTime = dateFormat.format(resultSet.getTimestamp("creationTime"));


            if (myLinkageCnt > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }

            out.println("<row id='" + serviceId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(serviceName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(type.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(typeUOM.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(unitPrice);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inCatalog);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            out.println("</row>");
            number++;
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (resultSet != null) {
                resultSet.close();
            }

            if (statement != null)
                statement.close();

            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
