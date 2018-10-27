<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Connection connection = null;
    Statement statement = null;
    Location location = (Location) session.getAttribute(Location.class.getName());
    ResultSet resultSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");
    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }

    System.out.println("location ==> " + location.getLocationId());

    connection = DatabaseConnector.getConnection();
    try {
        String locationQuery = " SELECT o.organizationName as supplier, contractNumber,internal, locationInputId,inputName,locationPrice, li.active, li.creationTime " +
                " FROM location_inputs li, inputs inp, contracts c, organizations o " +
                " WHERE li.locationId =  " +location.getLocationId()+
                " AND inp.inputId = li.inputId "+
                " AND o.organizationId = c.clientId "+
                " AND c.contractId = li.contractId ";


        String filterText = request.getParameter("filterText");
        //String filterText = request.getParameter("searchField");
        filterText = (filterText != null) ? filterText.trim() : "";
        if (!filterText.equals("*")) {
            String fieldConstraint = " AND inp.inputName like '%" + filterText + "%' ";
            locationQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + locationQuery + ") as tbl ";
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
        locationQuery += " ORDER BY contractNumber,inputName DESC  ";
        //and limit statements
        locationQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(locationQuery);
        String inputName,supplier;
        long locationInputId;
        boolean active = false;
        boolean internal = false;
        double locationPrice;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            locationInputId = resultSet.getLong("locationInputId");
            supplier = resultSet.getString("supplier");
            inputName = resultSet.getString("inputName");
            locationPrice = resultSet.getDouble("locationPrice");
            creationTime = resultSet.getTimestamp("creationTime");
            active = resultSet.getBoolean("active");
            internal = resultSet.getBoolean("internal");
            if(active){
                checked = 1;
            }else{
                checked = 0;
            }

            if (internal) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + locationInputId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(supplier);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K" + CurrencyFormatter.format(locationPrice, true));
            out.println("</cell>");
           /* out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");*/
            out.println("<cell>"+checked+"</cell>");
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
