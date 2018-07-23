<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;


    int prcnCount = 0;
    PreparedStatement provincePreparedStatement = null;
    ResultSet prcnCountResultSet = null;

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
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
        String provincesQuery = "select * from provinces ";
        String userConstraint = "";
        provincesQuery += userConstraint;


        String prcnCountQuery = "SELECT COUNT(*) as prcnCount FROM produce_receipts pr, towns t, districts d, provinces p, locations l " +
                "WHERE pr.bclId < 0 " +
                "AND pr.deliveredTo = l.locationId " +
                "AND l.townId = t.townId " +
                "AND t.districtId = d.districtId " +
                "AND d.provinceId = p.provinceId " +
                "AND p.provinceId = ?";

        provincePreparedStatement = connection.prepareStatement(prcnCountQuery);

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from provinces ";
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
        provincesQuery += " ORDER BY provinceName ASC  ";
        //and limit statements
        provincesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(provincesQuery);
        long provinceId;
        int number = Integer.parseInt(posStart) + 1;
        String provinceName;
        String contextPath = application.getContextPath();
        Boolean active = true;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            provinceId = resultSet.getLong("provinceId");
            provinceName = resultSet.getString("provinceName");

            provincePreparedStatement.setLong(1, provinceId);
            prcnCountResultSet = provincePreparedStatement.executeQuery();
            while (prcnCountResultSet.next()) {
                prcnCount = prcnCountResultSet.getInt("prcnCount");
            }


            if (prcnCount < 1) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + provinceId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(provinceName + " Province");
            out.println("</cell>");
            out.println("<cell>");
            out.println(prcnCount);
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
