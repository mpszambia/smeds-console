<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="java.sql.*" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement satellitePreparedStatement = null;
    ResultSet resultSet = null, prcnCountResultSet = null;
    Long districtId = Long.valueOf(request.getParameter("districtId"));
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
        String districtQuery = "SELECT l.*,d.districtName  FROM locations l , towns t, districts d " +
                " WHERE l.townId = t.townId " +
                " AND t.districtId = d.districtId " +
                " AND d.districtId = " + districtId +
                " AND l.locationType = '" + LocationType.SATELLITE_DEPOT + "'";
        String userConstraint = "";
        districtQuery += userConstraint;

        String prcnCountQuery = "SELECT COUNT(*) as prcnCount FROM produce_receipts pr " +
                " WHERE pr.bclId < 0 " +
                " AND pr.deliveredTo = ? ";

        satellitePreparedStatement = connection.prepareStatement(prcnCountQuery);

        //the count query should match the where clause above for discrimination only
        String districtCount = "select count(*) as cnt FROM districts d, towns t, locations l " +
                " WHERE l.townId = t.townId " +
                " AND t.districtId = d.districtId " +
                " AND d.districtId = " + districtId +
                " AND l.locationType = '" + LocationType.SATELLITE_DEPOT + "'";
        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(districtCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }
        //add order by
        districtQuery += " ORDER BY locationName ASC  ";
        //and limit statements
        districtQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        resultSet = statement.executeQuery(districtQuery);
        int number = Integer.parseInt(posStart) + 1;
        int prcnCount = 0;
        String satelliteName;
        long satelliteId = 0;
        String contextPath = application.getContextPath();
        Boolean active = true;
        String img = null;
        String processed = "";
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            satelliteId = resultSet.getLong("locationId");
            satelliteName = resultSet.getString("locationName");

            satellitePreparedStatement.setLong(1, satelliteId);
            prcnCountResultSet = satellitePreparedStatement.executeQuery();
            while (prcnCountResultSet.next()) {
                prcnCount = prcnCountResultSet.getInt("prcnCount");
            }

            if (prcnCount < 1) {
                processed = "Yes";
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                processed = "No";
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }

            out.println("<row id='" + satelliteId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(satelliteName) + " Satellite");
            out.println("</cell>");
            out.println("<cell>");
            out.println(prcnCount);
            out.println("</cell>");
            out.println("<cell>" + processed + "</cell>");//checkbox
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
            if (statement != null)
                statement.close();
            if (satellitePreparedStatement != null)
                satellitePreparedStatement.close();
            if (connection != null)
                connection.close();

        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }

    }


%>
