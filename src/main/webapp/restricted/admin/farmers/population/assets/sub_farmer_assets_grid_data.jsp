<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Long farmerId = Long.valueOf(request.getParameter("farmerId"));

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, yyyy");

    // define variables from incoming columnValuesArray
    String posStart = request.getParameter("posStart");
    if (posStart == null) {
        posStart = "0";
    }

    String count = request.getParameter("count");
    if (count == null) {
        count = "50";
    }

    connection = DatabaseConnector.getConnection();
    try {
        // Query to get farmer's production assets
        String assetQuery = "SELECT pat.assetTypeName, pa.assetReference, pa.units, " +
                "l.locationName, pa.creationTime as registrationDate, pa.assetId " +
                "FROM production_assets pa, production_asset_types pat, locations l " +
                "WHERE pa.assetTypeId = pat.assetTypeId " +
                "AND l.locationId = pa.locationId " +
                "AND pa.farmerId = " + farmerId;

        // the count query should match the where clause above
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + assetQuery + ") as tbl ";

        // if this is the first query - get total number of records in the query result
        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            resultSet = statement.executeQuery(sqlCount);
            resultSet.next();
            totalCount = resultSet.getString("cnt");
            resultSet.close();
        }

        // add order by
        assetQuery += " ORDER BY pa.creationTime DESC ";
        // and limit statements
        assetQuery += " LIMIT " + posStart + "," + count;

        statement = connection.createStatement();
        resultSet = statement.executeQuery(assetQuery);

        String assetTypeName, assetReference, locationName;
        long assetId;
        int units;
        Timestamp registrationDate = null;

        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");

        while (resultSet.next()) {
            assetId = resultSet.getLong("pa.assetId");
            assetTypeName = resultSet.getString("pat.assetTypeName");
            assetReference = resultSet.getString("pa.assetReference");
            units = resultSet.getInt("pa.units");
            locationName = resultSet.getString("l.locationName");
            registrationDate = resultSet.getTimestamp("registrationDate");

            String dateStr = "-";
            if (registrationDate != null) {
                dateStr = dateFormat.format(registrationDate);
            }

            String assetRefStr = (assetReference != null && !assetReference.isEmpty()) ? assetReference : "-";

            out.println("<row id='" + assetId + "'>");
            out.println("<cell>");
            out.println(assetTypeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(assetRefStr);
            out.println("</cell>");
            out.println("<cell>");
            out.println(units);
            out.println("</cell>");
            out.println("<cell>");
            out.println(locationName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateStr);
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
        } catch (SQLException sqe) {
            sqe.printStackTrace();
        }
    }
%>
