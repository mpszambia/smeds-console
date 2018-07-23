<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.console.tags.util.StringCaseTag" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());


    Connection connection = null;
    Statement statement = null;
    PreparedStatement mySchemeLinkagePreparedStatement = null;
    ResultSet organizationsResultSet = null, mySchemeLinkageResult = null;

    Long schemeId = scheme.getSchemeId();
    Long schemeOwnerId = scheme.getSchemeOwnerId();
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
    String contractsQuery = null;
    try {
        contractsQuery = "SELECT cl.organizationName as clientName, cl.organizationType as clientType,sp.organizationId, sp.organizationName, sp.organizationType, c.contractType,c.contractNumber,c.contractId, c.creationTime " +
                " FROM scheme_contracts sc, contracts c, organizations cl, organizations sp " +
                " WHERE sc.contractId = c.contractId " +
                " AND c.contractorId = sp.organizationId " +
                " AND c.clientId = cl.organizationId " +
                " AND sc.schemeId = " + schemeId;


        String userConstraint = "";
        contractsQuery += userConstraint;
        //the count query should match the where clause above for discrimination only
        String sqlCountQuery = "SELECT count(*) as cnt  FROM (" + contractsQuery + ") as tbl";

        /*query for number of linkages that the agro-dealer is providing to an organization*/
        String mySchemeLinkagesQuery = "SELECT COUNT(*) as myLinkageCnt " +
                " FROM scheme_contracts bl " +
                " WHERE bl.schemeId = ? " +
                " AND bl.contractId = ? ";


        mySchemeLinkagePreparedStatement = connection.prepareStatement(mySchemeLinkagesQuery);

        String totalCount = "";
        if (posStart.equals("0")) {
            statement = connection.createStatement();
            System.out.println("sqlCountQuery ==> " + sqlCountQuery);
            organizationsResultSet = statement.executeQuery(sqlCountQuery);
            organizationsResultSet.next();
            totalCount = organizationsResultSet.getString("cnt");
            organizationsResultSet.close();
        }
        //add order by
        contractsQuery += " ORDER BY contractId DESC  ";
        //and limit statements
        contractsQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        int number = Integer.parseInt(posStart) + 1;
        int mySchemeLinkageCnt = 0;
        String organizationName, clientName, creationTime, contractNumber;
        long contractId = 0;
        long serviceProviderId = 0;
        ServicesType contractType = null;
        String contextPath = application.getContextPath();
        String img = null;
        int checked = 0;

        organizationsResultSet = statement.executeQuery(contractsQuery);
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (organizationsResultSet.next()) {
            contractId = organizationsResultSet.getLong("contractId");
            serviceProviderId = organizationsResultSet.getLong("sp.organizationId");
            clientName = organizationsResultSet.getString("clientName");
            organizationName = organizationsResultSet.getString("sp.organizationName");

            contractNumber = organizationsResultSet.getString("contractNumber");
            contractType = ServicesType.resolve(organizationsResultSet.getString("contractType"));
            creationTime = dateFormat.format(organizationsResultSet.getTimestamp("c.creationTime"));

            mySchemeLinkagePreparedStatement.setLong(1, schemeId);
            mySchemeLinkagePreparedStatement.setLong(2, contractId);
            mySchemeLinkageResult = mySchemeLinkagePreparedStatement.executeQuery();
            while (mySchemeLinkageResult.next()) {
                mySchemeLinkageCnt = mySchemeLinkageResult.getInt("myLinkageCnt");
            }

            if (mySchemeLinkageCnt > 0) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                checked = 1;
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                checked = 0;
            }

            out.println("<row id='" + contractId + "'>");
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
            out.println(StringCaseTag.title(clientName));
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
