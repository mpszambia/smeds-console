<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationServiceType" %>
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
    PreparedStatement mySchemeLinkagePreparedStatement = null;
    ResultSet organizationsResultSet = null, mySchemeLinkageResult = null;
    Long schemeId = Long.valueOf(request.getParameter("schemeId"));
    Long schemeOwnerId = Long.valueOf(request.getParameter("schemeOwnerId"));
    String posStart = request.getParameter("posStart");
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yy HH:mm:ss");

    if (posStart == null) {
        posStart = "0";
    }
    String count = request.getParameter("count");
    if (count == null) {
        count = "100";
    }
    connection = DatabaseConnector.getConnection();
    try {
        String contractsQuery = "SELECT o.*, c.contractType,c.contractNumber FROM scheme_contracts sc, contracts c, organizations o " +
                " WHERE sc.contractId = c.contractId " +
                " AND c.contractorId = o.organizationId " +
                " AND sc.schemeId = "+ schemeId;
        String userConstraint = "";
        contractsQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT count(*) as cnt  FROM ("+contractsQuery+") as tbl";

         /*query for number of linkages that the agro-dealer is providing to an organization*/
        String mySchemeLinkagesQuery = "SELECT COUNT(*) as myLinkageCnt " +
                " FROM business_links bl " +
                " WHERE bl.schemeId = ? "+
                " AND bl.providerId = ? ";


        mySchemeLinkagePreparedStatement = connection.prepareStatement(mySchemeLinkagesQuery);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            organizationsResultSet = statement.executeQuery(sqlCount);
            organizationsResultSet.next();
            totalCount = organizationsResultSet.getString("cnt");
            organizationsResultSet.close();
        }
        //add order by
        contractsQuery += " ORDER BY organizationType,organizationName DESC  ";
        //and limit statements
        contractsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart)+1;
        int  mySchemeLinkageCnt = 0;
        String organizationName,creationTime,contractNumber;
        long organizationId = 0;
        OrganizationType organizationType = null;
        OrganizationServiceType contractType = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;
        organizationsResultSet = statement.executeQuery(contractsQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (organizationsResultSet.next()) {
            organizationId = organizationsResultSet.getLong("organizationId");
            organizationName = organizationsResultSet.getString("organizationName");
            contractNumber = organizationsResultSet.getString("contractNumber");
            organizationType = OrganizationType.resolve(organizationsResultSet.getString("organizationType"));
            contractType = OrganizationServiceType.resolve(organizationsResultSet.getString("contractType"));
            creationTime = dateFormat.format(organizationsResultSet.getTimestamp("creationTime"));

            mySchemeLinkagePreparedStatement.setLong(1, schemeId);
            mySchemeLinkagePreparedStatement.setLong(2, organizationId);
            mySchemeLinkageResult =  mySchemeLinkagePreparedStatement.executeQuery();
            while(mySchemeLinkageResult.next()){
                mySchemeLinkageCnt = mySchemeLinkageResult.getInt("myLinkageCnt");
            }

            if (mySchemeLinkageCnt > 0) {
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
            out.println(organizationType.getName());
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractType.getReadableValue());
            out.println("</cell>");
            out.println("<cell>");
            out.println(contractNumber);
            out.println("</cell>");
            out.println("<cell>");
            out.println(creationTime);
            out.println("</cell>");
            /*out.println("<cell>"+checked+"</cell>");*/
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
            if (mySchemeLinkageResult != null) {
                mySchemeLinkageResult.close();
            }
            if (statement != null)
                statement.close();
            if (mySchemeLinkagePreparedStatement != null)
                mySchemeLinkagePreparedStatement.close();
            if (connection != null)
                connection.close();

        } catch (Throwable sqe) {
            sqe.printStackTrace();
        }

    }


%>
