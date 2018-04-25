<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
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
    Boolean schemeRegisteredInputs = Boolean.valueOf(request.getParameter("registered"));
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

        if (schemeRegisteredInputs) {
           /* catalogQuery = "SELECT  o.organizationCode,o.organizationName, ip.*,sp.contractId, sp.schemeCost,sp.allocationQty, pt.typeName as typeOfInput " +
                    " FROM inputs ip, organizations o,input_types pt, scheme_inputs sp,inputs_catalog ic, contracts c   " +
                    " WHERE o.organizationId = c.contractorId  "+
                    " AND c.contractorId = ic.distributorId  "+
                    " AND sp.inputId = ic.inputId  "+
                    " AND sp.inputId = ip.inputId  "+
                    " AND pt.typeId = ip.inputType " +
                    " AND sp.schemeId =  "+schemeId;*/
           /* catalogQuery = " SELECT c.contractId, inp.inputId, c.contractNumber, o.organizationName, inp.inputName, ip.typeName AS typeOfInput,inp.unitPrice , si.schemeCost  " +
                    " FROM scheme_inputs si, organizations o, contracts c, inputs inp, inputs_catalog ic, input_types ip " +
                    " WHERE o.organizationId = c.contractorId " +
                    " AND si.contractId = c.contractId " +
                    " AND inp.inputId = si.inputId " +
                    " AND ic.inputId = inp.inputId " +
                    " AND ic.distributorId = o.organizationId " +
                    " AND ip.typeId = inp.inputType"+
                    " AND si.schemeId =  "+schemeId;    */

            catalogQuery = " SELECT ci.inputId, inp.inputName,c.contractNumber,o.organizationCode,c.contractId,o.organizationName, pt.typeName AS typeOfInput, inp.unitPrice,si.schemeCost " +
                    " FROM scheme_contracts sc, contract_inputs ci, contracts c, inputs inp, organizations o,input_types pt, scheme_inputs si " +
                    " WHERE ci.contractId = sc.contractId " +
                    " AND inp.inputId = ci.inputId " +
                    " AND pt.typeId = inp.inputType  " +
                    " AND o.organizationId = c.contractorId " +
                    " AND c.contractId = ci.contractId " +
                    " AND si.contractId = c.contractId " +
                    " AND sc.schemeId =  "+schemeId;
        } else {
            /*catalogQuery = " SELECT ip.*,o.organizationCode,c.contractId,o.organizationName, pt.typeName AS typeOfInput " +
                    " FROM scheme_contracts sc, schemes s, contracts c, organizations o,input_types pt, inputs ip, inputs_catalog ic  " +
                    " WHERE sc.schemeId = s.schemeId " +
                    " AND pt.typeId = ip.inputType " +
                    " AND ip.inputId NOT IN (SELECT sp.inputId FROM scheme_inputs sp) " +
                    " AND c.contractId = sc.contractId " +
                    " AND ip.inputId = ic.inputId "+
                    " AND ic.distributorId = c.contractorId "+
                    " AND c.contractorId = o.organizationId " +
                    " AND s.schemeId = "+schemeId; */

            catalogQuery = " SELECT ip.*,o.organizationCode,c.contractId,o.organizationName, pt.typeName AS typeOfInput " +
                    " FROM scheme_contracts sc, schemes s, contracts c, organizations o,input_types pt, inputs ip, inputs_catalog ic  " +
                    " WHERE sc.schemeId = s.schemeId " +
                    " AND pt.typeId = ip.inputType " +
                    " AND ip.inputId NOT IN (SELECT ci.inputId FROM contract_inputs ci, scheme_contracts sc " +
                    " WHERE ci.contractId = sc.contractId " +
                    " AND sc.schemeId = "+schemeId+")    " +
                    " AND c.contractId = sc.contractId " +
                    " AND ip.inputId = ic.inputId "+
                    " AND ic.distributorId = c.contractorId "+
                    " AND c.contractorId = o.organizationId " +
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
            String fieldConstraint = " AND inputName like '%" + fieldValue + "%' ";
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
        catalogQuery += " ORDER BY organizationName,inputName ASC  ";
        //and limit statements
        catalogQuery += " LIMIT " + posStart + "," + count;
        statement = connection.createStatement();
       /* if(schemeRegisteredInputs) {
            System.out.println("Registered inputs ===> " + catalogQuery);
        } else{
            System.out.println("Not registered inputs ===> " + catalogQuery);
        }*/
        resultSet = statement.executeQuery(catalogQuery);
        long inputId = -1,contractId = -1;
        String inputName, productType, contractNumber = "",unitPrice="0",schemeCost = "0",allocationQty="0", organizationCode,organizationName;
        String contextPath = application.getContextPath();
        String img = null;
        out.println("<rows total_count='" + totalCount + "' pos='" + posStart + "'>");
        while (resultSet.next()) {
            inputId = resultSet.getLong("inputId");
            if(!schemeRegisteredInputs) {
                contractId = resultSet.getLong("contractId");
            }
            inputName = resultSet.getString("inputName");
            productType = resultSet.getString("typeOfInput");
            organizationName = resultSet.getString("organizationName");
           
            if(schemeRegisteredInputs) {
                unitPrice = resultSet.getString("unitPrice");
                schemeCost = resultSet.getString("schemeCost");
                contractNumber = resultSet.getString("contractNumber");
            }
            if (schemeRegisteredInputs) {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/green.gif";
                out.println("<row id='" + inputId + "'>");
            } else {
                img = contextPath + "/dhtmlx/datagrid/codebase/imgs/red.gif";

                out.println("<row id='" + inputId + "@" + contractId + "'>");
            }
            out.println("<cell>");
            out.println(img);
            out.println("</cell>");
            if(schemeRegisteredInputs) {
                out.println("<cell>");
                out.println(contractNumber);
                out.println("</cell>");
            }
            out.println("<cell>");
            out.println(inputName);
            out.println("</cell>");
            out.println("<cell>");
            out.println(productType);
            out.println("</cell>");
            out.println("<cell>");
            out.println(organizationName);
            out.println("</cell>");

            if(schemeRegisteredInputs){
                out.println("<cell>");
                out.println("K"+unitPrice);
                out.println("</cell>");
                out.println("<cell>");
                out.println("K"+schemeCost);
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
