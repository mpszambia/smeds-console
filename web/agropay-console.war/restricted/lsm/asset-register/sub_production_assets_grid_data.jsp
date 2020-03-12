<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.RoleType" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    //testing git upload
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role currentRole = currentUser.getRole();
    boolean globalQuery = false;
    if (currentRole.getRoleType() == RoleType.ADMIN) {
        globalQuery = true;
    }

    Connection connection = null;
    Statement statement = null;
    PreparedStatement assetFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet assetFarmerSet = null;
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

    connection = DatabaseConnector.getConnection();
    String assetTypesQuery = null;
    try {

            assetTypesQuery = " SELECT * FROM production_asset_types pat where  pat.assetTypeId =  1 ";

        String userConstraint = "";
        assetTypesQuery += userConstraint;

        String assetFarmerCntQuery = " SELECT COUNT(DISTINCT(pa.farmerId)) AS farmerCnt, SUM(pa.units) AS num " +
                " FROM production_assets pa WHERE pa.assetTypeId = ?";

        String filterText = request.getParameter("filterText");
        filterText = (filterText != null) ? filterText.trim() : "";
        if (!filterText.equals("")) {
            String fieldConstraint = " AND assetReference like '%" + filterText + "%' ";
            assetTypesQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM (" + assetTypesQuery + ") as tbl ";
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
        assetTypesQuery += " ORDER BY  assetTypeName ASC  ";
        //and limit statements
        assetTypesQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        assetFarmerCntStatement = connection.prepareStatement(assetFarmerCntQuery);
        resultSet = statement.executeQuery(assetTypesQuery);
        String assetTypeName, assetCode;
        long assetTypeId;
        boolean active = false;
        int farmerCnt = 0;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        double volume = 0D;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            assetTypeId = resultSet.getLong("assetTypeId");
            active = resultSet.getBoolean("active");
            assetTypeName = resultSet.getString("assetTypeName");
            creationTime = resultSet.getTimestamp("creationTime");
            assetFarmerCntStatement.setLong(1, assetTypeId);
            assetFarmerSet = assetFarmerCntStatement.executeQuery();
            while (assetFarmerSet.next()) {
                farmerCnt = assetFarmerSet.getInt("farmerCnt");
                volume = assetFarmerSet.getDouble("num");
            }
            if (active) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + assetTypeId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");

            out.println("<cell>");
            out.println(assetTypeName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(CurrencyFormatter.format(volume,false));
            out.println("</cell>");

            out.println("<cell>");
            out.println(farmerCnt);
            out.println("</cell>");
            out.println("<cell>");
            out.println(dateFormat.format(creationTime));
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
