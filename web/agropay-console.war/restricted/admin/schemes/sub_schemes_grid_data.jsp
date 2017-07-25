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
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    Role currentRole = currentUser.getCurrentRole();
    boolean globalQuery = false;
    if(currentRole.getRoleType()== RoleType.ADMIN){
        globalQuery = true;
    }

    Connection connection = null;
    Statement statement = null;
    PreparedStatement schemeFarmerCntStatement = null;
    ResultSet resultSet = null;
    ResultSet schemeFarmerSet = null;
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

    String schemeOwner = null;
    connection = DatabaseConnector.getConnection();
    String schemeQuery = null;
    try {
        if(globalQuery) {
            schemeQuery = "SELECT sc.*,c.commodityName , o.organizationName " +
                    " FROM schemes sc, organizations o, commodities c " +
                    " where sc.schemeCommodityId = c.commodityId " +
                    " and sc.schemeOwnerId = o.organizationId " +
                    " and sc.active = true ";
        }else{
            schemeQuery = "SELECT sc.*,c.commodityName , o.organizationName " +
                    " FROM schemes sc, organizations o, commodities c " +
                    " where sc.schemeCommodityId = c.commodityId " +
                    " and sc.schemeOwnerId = o.organizationId " +
                    " and o.organizationId = " + currentUser.getOrganizationId() +
                    " and sc.active = true ";

        }
        String userConstraint = "";
        schemeQuery += userConstraint;

        String schemeFarmerCntQuery = "SELECT COUNT(*) AS farmerCnt FROM scheme_farmers sf WHERE sf.schemeId = ?";


        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
            if (!fieldValue.equals("")) {
            String fieldConstraint = " AND sc.schemeName like '%" + fieldValue + "%' OR sc.schemeCode like '%"+fieldValue+"%' ";
            schemeQuery += fieldConstraint;
        }
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+schemeQuery+") as tbl ";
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
        schemeQuery += " ORDER BY  sc.schemeId DESC  ";
        //and limit statements
        schemeQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        schemeFarmerCntStatement = connection.prepareStatement(schemeFarmerCntQuery);
        resultSet = statement.executeQuery(schemeQuery);
        String schemeName,schemeCode, commodityName;
        long schemeId;
        boolean active = false;
        double schemeCapital = 0;
        int farmerCnt=0,capacity, minimum, maximum;
        Timestamp creationTime = null;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {

            schemeId = resultSet.getLong("schemeId");
            schemeName = resultSet.getString("schemeName");
            commodityName = resultSet.getString("commodityName");
            schemeCode = resultSet.getString("schemeCode");
            schemeOwner = resultSet.getString("o.organizationName");
            schemeCapital = resultSet.getDouble("schemeCapital");
            creationTime = resultSet.getTimestamp("sc.creationTime");
            schemeFarmerCntStatement.setLong(1, schemeId);
            schemeFarmerSet = schemeFarmerCntStatement.executeQuery();
            while(schemeFarmerSet.next()){
                farmerCnt = schemeFarmerSet.getInt("farmerCnt");
            }
            if (farmerCnt>0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
            }
            out.println("<row id='" + schemeId + "'>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemeCode);
            out.println("</cell>");
            out.println("<cell>");
            out.println(schemeName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(commodityName);
            out.println("</cell>");

            out.println("<cell>");
            out.println(schemeOwner);
            out.println("</cell>");
            out.println("<cell>");
            out.println("K"+CurrencyFormatter.format(schemeCapital,false));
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
