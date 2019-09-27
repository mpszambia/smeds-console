<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="org.joda.time.DateTime" %>
<%@ page import="java.sql.*" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;

    int prcnCount = 0;
    PreparedStatement districtPreparedStatement = null;
    ResultSet prcnCountResultSet = null;

    Long provinceId = Long.valueOf(request.getParameter("provinceId"));
    Long regionalOfficeId = null;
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


        String districtQuery = "select * from districts d where d.provinceId = " + provinceId;
        String userConstraint = "";
        districtQuery += userConstraint;

        String prcnCountQuery = "SELECT COUNT(*) as prcnCount FROM produce_receipts pr, towns t, districts d, provinces p, locations l " +
                "WHERE pr.bclId < 0 " +
                "AND pr.deliveredTo = l.locationId " +
                "AND l.townId = t.townId " +
                "AND t.districtId = d.districtId " +
                "AND d.provinceId = p.provinceId " +
                "AND d.districtId = ?";

        districtPreparedStatement = connection.prepareStatement(prcnCountQuery);

        //the count query should match the where clause above for discrimination only
        String sqlCount = "select count(*) as cnt from districts d where d.provinceId = " + provinceId;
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
        districtQuery += " ORDER BY districtName ASC  ";
        //and limit statements
        districtQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();

        resultSet = statement.executeQuery(districtQuery);
        long districtId, qty;
        int number = Integer.parseInt(posStart) + 1;
        String districtName;
        DateTime receiptDate;
        String contextPath = application.getContextPath();
        Boolean active = true;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            districtId = resultSet.getLong("districtId");
            districtName = resultSet.getString("districtName");
            districtPreparedStatement.setLong(1, districtId);
            prcnCountResultSet = districtPreparedStatement.executeQuery();
            while (prcnCountResultSet.next()) {
                prcnCount = prcnCountResultSet.getInt("prcnCount");
            }

            if (prcnCount < 1) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + districtId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(districtName + " District");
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
            if (resultSet != null) {
                resultSet.close();
            }
            if (prcnCountResultSet != null) {
                prcnCountResultSet.close();
            }
            if (statement != null) {
                statement.close();
            }
            if (districtPreparedStatement != null) {
                districtPreparedStatement.close();
            }
            if (connection != null) {
                connection.close();
            }

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
