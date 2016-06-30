<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.BusinessLinkType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    Connection connection = null;
    Statement statement = null;
    PreparedStatement myLocationCntPreparedStatement = null;
    ResultSet organizationsResultSet = null, myLocationCntResult = null;
    Long productId = Long.valueOf(request.getParameter("productId"));
    System.out.println("productId = " + productId);
    Long serviceRecipientId = Long.valueOf(request.getParameter("serviceRecipientId"));
    System.out.println("serviceRecipientId = " + serviceRecipientId);
    //Organization schemeOwner = ConsoleApplicationCore.getInstance().getOrganizationResource().getOrganizationById(serviceRecipientId).getPayload();
    String posStart = request.getParameter("posStart");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");
    BusinessLinkType serviceType = BusinessLinkType.DISTRIBUTION;


    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String productDistributorQuery = "SELECT p.* " +
                "FROM business_links bl, organizations p " +
                "WHERE bl.businessLinkType = '" +serviceType.getType()+"'"+
                "AND p.organizationId = bl.providerId " +
                "AND bl.recipientId = "+ serviceRecipientId;
        String userConstraint = "";
        productDistributorQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(*) as cnt  FROM ("+productDistributorQuery+") as tbl";

         /*query for number of locations that the distributor has*/
        String mySchemeLinkagesQuery = "SELECT COUNT(*) as myLocationCnt " +
                " FROM locations l " +
                " WHERE l.parentOrganizationId = ? ";


        myLocationCntPreparedStatement = connection.prepareStatement(mySchemeLinkagesQuery);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            organizationsResultSet = statement.executeQuery(sqlCount);
            organizationsResultSet.next();
            totalCount = organizationsResultSet.getString("cnt");
            organizationsResultSet.close();
        }
        //add order by
        productDistributorQuery += " ORDER BY organizationType,organizationName ASC  ";
        //and limit statements
        productDistributorQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart)+1;
        int  myLocationCnt = 0;
        String organizationName,creationTime;
        long organizationId = 0;
        OrganizationType type = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        organizationsResultSet = statement.executeQuery(productDistributorQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (organizationsResultSet.next()) {
            organizationId = organizationsResultSet.getLong("organizationId");
            organizationName = organizationsResultSet.getString("organizationName");
            type = OrganizationType.resolve(organizationsResultSet.getString("organizationType"));
            creationTime = dateFormat.format(organizationsResultSet.getTimestamp("creationTime"));

            myLocationCntPreparedStatement.setLong(1, organizationId);
            myLocationCntResult =  myLocationCntPreparedStatement.executeQuery();
            while(myLocationCntResult.next()){
                myLocationCnt = myLocationCntResult.getInt("myLocationCnt");
            }

            if (myLocationCnt > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }

            out.println("<row id='" + organizationId + "'>");
            out.println("<cell>");
            out.println(number);
            out.println("</cell>");
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(StringCaseTag.title(organizationName));
            out.println("</cell>");
            out.println("<cell>");
            out.println(type.getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(myLocationCnt);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
           /* out.println("<cell>"+checked+"</cell>");*/
            out.println("</row>");
            number++;
        }

        out.write("</rows>");
    } catch (Throwable ex) {
        ex.printStackTrace();
    } finally {

        try {
            if (organizationsResultSet != null) {
                organizationsResultSet.close();
            }
            if (myLocationCntResult != null) {
                myLocationCntResult.close();
            }
            if (statement != null)
                statement.close();
            if (myLocationCntPreparedStatement != null)
                myLocationCntPreparedStatement.close();
            if (connection != null)
                connection.close();

        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }

    }


%>
