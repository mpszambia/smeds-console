<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    String output = "-4|Unknown error.";
    try{

        Long supplyContractId = Long.valueOf(request.getParameter("supplyContractId"));
        Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(supplyContractId).getPayload();
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        map = new HashMap<String,String>();
        map.put("contractNumber",contract.getContractNumber());
        map.put("contractDescription",contract.getContractDescription());
        map.put("clientName",contract.getClient().getOrganizationName());
        map.put("transactionType",contract.getTransactionType().getReadAbleValue());
        map.put("unitPrice",contract.getUnitPrice());
        map.put("contractVolume",contract.getContractVolume());
        map.put("deliveredVolume",contract.getDeliveredVolume());
        map.put("productId",contract.getProductId());
        jsonData.add(map);

        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>
