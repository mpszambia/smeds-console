<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="org.hibernate.Session" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Session hbmSession = null;
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    // define variables from incoming columnValuesArray
    Long transporterId = Long.valueOf(request.getParameter("transporterId"));
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }


    Boolean searching = false;
    connection = DatabaseConnector.getConnection();
    try {


        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String vehicleQuery = " SELECT * from vehicles vc where parentOrganizationId =  " + transporterId;
        String userConstraint = "";
        vehicleQuery += userConstraint;
        String vehicleOwner = null;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt " +
                " FROM (" + vehicleQuery + ") as tbl ";
        sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " WHERE vc.licensePlateNumber like '%" + fieldValue + "%' ";
            vehicleQuery += fieldConstraint;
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
        vehicleQuery += " ORDER BY vc.licensePlateNumber,vc.committed ASC  ";
        //and limit statements
        vehicleQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(vehicleQuery);

        String licensePlateNumber;
        long vehicleId;
        String truckId;
        String tareWeight;
        String grossWeight;
        Timestamp creationTime;
        String contextPath = application.getContextPath();
        String img = null;
        boolean committed = true;
        int number = Integer.parseInt(posStart) + 1;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            vehicleId = resultSet.getLong("vc.vehicleId");
            tareWeight = resultSet.getString("vc.tareWeight");
            grossWeight = resultSet.getString("vc.grossWeight");
            creationTime = resultSet.getTimestamp("vc.creationTime");
            committed = resultSet.getBoolean("vc.committed");
            licensePlateNumber = resultSet.getString("vc.licensePlateNumber");

            if (creationTime == null) {
                creationTime = new Timestamp(System.currentTimeMillis());
            }

            if (committed) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            }

            if (tareWeight == null || tareWeight.length() < 1) {
                tareWeight = "-";
            }

            if (grossWeight == null || grossWeight.length() < 1) {
                grossWeight = "-";
            }

            licensePlateNumber = (licensePlateNumber == null) ? "" : licensePlateNumber;
            out.println("<row id='" + vehicleId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(licensePlateNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(tareWeight);
            out.println("</cell>");
            out.println("<cell>");
            out.println(grossWeight);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
            out.println("</cell>");
            out.println("</row>");
            number++;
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
