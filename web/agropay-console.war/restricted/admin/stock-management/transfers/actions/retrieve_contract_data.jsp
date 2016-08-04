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

        String contractType = request.getParameter("contractType");
        List<Contract> contracts = ConsoleApplicationCore.getInstance().getContractResource().getByType(contractType).getPayload().getValues();
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        for (Contract contract : contracts) {
            map = new HashMap<String,String>();
            map.put("contractId",contract.getContractId());
            map.put("contractNumber",contract.getContractNumber());
            map.put("clientName",contract.getClient().getOrganizationName());
            map.put("productId",contract.getProductId());
            jsonData.add(map);
        }
        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>
