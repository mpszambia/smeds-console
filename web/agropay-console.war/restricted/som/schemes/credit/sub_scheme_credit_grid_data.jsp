<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.FinancialProductType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ page import="java.text.SimpleDateFormat" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");

    Scheme scheme = (Scheme) session.getAttribute(Scheme.class.getName());

    Connection connection = null;
    Statement statement = null;
    ResultSet resultSet = null;
    Boolean schemeRegisteredCredits = Boolean.valueOf(request.getParameter("registered"));
    Long schemeId = scheme.getSchemeId();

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
    try {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM, YYYY");
        String catalogQuery = "";

        if (schemeRegisteredCredits) {
            catalogQuery = "  SELECT  o.organizationCode,o.organizationName, fp.*,scp.contractId, scp.schemeInterestRate " +
                    " FROM financial_products fp, organizations o, scheme_credit_products scp  " +
                    " WHERE o.organizationId = fp.providerId  " +
                    " AND fp.productId = scp.financialProductId  " +
                    " AND scp.schemeId = "+schemeId;
        } else {
            catalogQuery = " SELECT fp.*,o.organizationCode,c.contractId,o.organizationName  " +
                    " FROM scheme_contracts sc, schemes s, contracts c, organizations o, financial_products fp  " +
                    " WHERE sc.schemeId = s.schemeId   " +
                    " AND fp.productId NOT IN ( " +
                    " SELECT scp.financialProductId " +
                    " FROM scheme_credit_products scp)  " +
                    " AND c.contractId = sc.contractId  " +
                    " AND fp.providerId = c.contractorId " +
                    " AND c.contractorId = o.organizationId  " +
                    " AND s.schemeId = "+schemeId;
        }
        String userConstraint = "";
        catalogQuery += userConstraint;

        //the count query should match the where clause above for discrimination only
        String sqlCount = "SELECT COUNT(*) as cnt FROM ("+catalogQuery+") as tbl ";
        // sqlCount += userConstraint;

        String fieldValue = request.getParameter("searchField");
        fieldValue = (fieldValue != null) ? fieldValue.trim() : "";
        if (!fieldValue.equals("")) {
            String fieldConstraint = " AND fp.productName like '%" + fieldValue + "%' ";
            catalogQuery += fieldConstraint;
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
        catalogQuery += " ORDER BY fp.productName ASC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
        System.out.println("catalogQuery ==> " + catalogQuery);

        resultSet = statement.executeQuery(catalogQuery);
        long productId = -1,contractId = -1;
        String productName, productType, interestRate="0",schemeInterestRate = "0",duration="0", organizationCode,organizationName;
        String contextPath = application.getContextPath();
        Boolean active = null;
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            productId = resultSet.getLong("productId");
            if(!schemeRegisteredCredits) {
                contractId = resultSet.getLong("contractId");
            }
            productName = resultSet.getString("productName");
            productType = FinancialProductType.resolve(resultSet.getString("type")).getReadableValue();
            organizationCode = resultSet.getString("organizationCode");
            organizationName = resultSet.getString("organizationName");
            interestRate = resultSet.getString("interestRate");
            active = resultSet.getBoolean("fp.active");
            if(schemeRegisteredCredits) {
                schemeInterestRate = resultSet.getString("schemeInterestRate");
                duration = resultSet.getString("duration");
            }
            if (schemeRegisteredCredits) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                out.println("<row id='" + productId + "'>");
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";
                out.println("<row id='" + productId + "@" + contractId + "'>");
            }
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType);
            out.println("</cell>");
            if(schemeRegisteredCredits) {
                out.println("<cell>");
                out.println(organizationCode);
                out.println("</cell>");
            }else{
                out.println("<cell>");
                out.println(organizationName);
                out.println("</cell>");
            }
            if(schemeRegisteredCredits){
                out.println("<cell>");
                out.println(interestRate+"%");
                out.println("</cell>");
                out.println("<cell>");
                out.println(schemeInterestRate+"%");
                out.println("</cell>");
                out.println("<cell>");
                out.println(duration);
                out.println("</cell>");
            }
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
