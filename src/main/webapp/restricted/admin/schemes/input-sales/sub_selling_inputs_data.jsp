<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String salesQuery =
                "SELECT i.inputId,i.inputName,it.typeName,i.active, " +
                        "       IFNULL(si.schemeId,0) as schemeId, " +
                        "       IFNULL(si.schemeCost,0) as purchasePrice " +
                        "       FROM inputs i " +
                        "       LEFT JOIN  scheme_inputs si " +
                        "       ON i.inputId = si.inputId " +
                        "      LEFT JOIN input_types it " +
                        "      ON it.typeId = i.inputType ";
        String userConstraint = "";
        salesQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from (" + salesQuery + ") as tbl ";
        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.isEmpty() && !fieldValue.equals("*")) {
            String fieldConstraint = " AND ( i.inputName  like '%" + fieldValue + "%' ) ";
            salesQuery += fieldConstraint;
        }
        //add order by
        salesQuery += " ORDER BY inputName ASC  ";
        //and limit statements
        statement = connection.createStatement();

        resultSet = statement.executeQuery(salesQuery);

        long inputId = 0;
        double purchasePrice = 0;
        String inputName, typeName;
        Long schemeId = null;
        String contextPath = application.getContextPath();
        boolean active = false;
        String status = null;
        String img = null;
        int check = 0;
        out.println("<rows>");
        while (resultSet.next()) {
            inputId = resultSet.getLong("inputId");
            inputName = resultSet.getString("inputName");
            typeName = resultSet.getString("typeName");
            purchasePrice = resultSet.getDouble("purchasePrice");
            active = resultSet.getBoolean("i.active");
            schemeId = resultSet.getLong("schemeId");
            if (schemeId>0 && active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                check = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                check = 0;
            }
            status = active?"Yes":"No";
            out.println("<row id='" + inputId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(typeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(CurrencyFormatter.format(purchasePrice,true));
            out.println("</cell>");
            out.println("<cell>");
            out.println(status);
            out.println("</cell>");
            out.println("<cell>"+check+"</cell>");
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
