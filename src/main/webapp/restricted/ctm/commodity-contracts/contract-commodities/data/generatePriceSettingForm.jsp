<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.DatabaseConnector" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.ads.agropay.persistence.views.enums.CommissionType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.sql.Statement" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    Connection connection = DatabaseConnector.getConnection();
    // define variables from incoming values
    long inputId = Long.parseLong(request.getParameter("inputId"));
    Contract contract = (Contract) session.getAttribute(Contract.class.getName());
    long distributorId = 0;
    long outletOwnerId = 0;
    if (com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType()) == ServicesType.INPUT_DISTRIBUTION) {
        distributorId = contract.getClientId();
        outletOwnerId = contract.getContractorId();
    } else if (com.ads.agropay.persistence.views.enums.ServicesType.resolve(contract.getContractType()) == ServicesType.INPUT_SUPPLY) {
        distributorId = contract.getContractorId();
        outletOwnerId = contract.getClientId();
    }

    Statement statement = null;
    ResultSet resultSet = null;
    String inputsQuery = "select inp.inputName,ic.catalogPrice, o.organizationName AS productOwner, o2.organizationName AS distributor, o3.organizationName as seller " +
            " from inputs_catalog ic, inputs inp, organizations o,  organizations o2, organizations o3 " +
            " where inp.inputId = ic.inputId " +
            " and ic.distributorId = " + distributorId +
            " and inp.inputId =  " + inputId +
            " AND inp.productOwner = o.organizationId " +
            " AND ic.distributorId = o2.organizationId" +
            " AND o3.organizationId = " + outletOwnerId;
    try {
        // Execute the query
        statement = connection.createStatement();
        resultSet = statement.executeQuery(inputsQuery);

        while (resultSet.next()) {
            String inputName = resultSet.getString("inputName");
            String catalogPrice = resultSet.getString("catalogPrice");
            String distributor = resultSet.getString("distributor");
            String productOwner = resultSet.getString("productOwner");
            String seller = resultSet.getString("seller");
            out.println("<items>");
            out.println("<item type=\"settings\"  inputWidth=\"60\"  position=\"label-left\" labelWidth=\"auto\" />");
            out.println("<item type=\"label\" label=\"Input: " + inputName + "\"/>");
            out.println("<item type=\"label\" label=\"Manufacturer: " + productOwner + "\"/>");
            out.println("<item type=\"label\"  label=\"Distributor : " + distributor + "\"  />");
            out.println("<item type=\"label\"  label=\"Distributor Price: K" + catalogPrice + "\"   name=\"catalogPrice\"  />");
            out.println("<item type=\"input\" offsetLeft=\"5\" name=\"locationPrice\" label=\"Price at " + seller + ": K\"/>");
            out.println("<item type=\"label\"  label=\"Commission Type:\"  />");
            out.println("<item type=\"radio\" offsetLeft=\"45\"  name=\"commissionType\" value=\"" + CommissionType.PERCENTAGE + "\" position=\"label-left\" label=\"Percentage Commission\">");
            out.println("<item type=\"input\" offsetLeft=\"60\" name=\"commissionPercentage\" label=\"Enter Percentage: \"/>");
            out.println("</item>");
            out.println("<item type=\"radio\" offsetLeft=\"45\" name=\"commissionType\" value=\"" + CommissionType.FIXED + "\" position=\"label-left\" label=\"Fixed Commission\">");
            out.println("<item type=\"input\" offsetLeft=\"60\" name=\"commissionFixed\" label=\"Enter Value: K\"/>");
            out.println("</item>");

            /*End location setup*/
            out.write("</items>");
        }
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

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
