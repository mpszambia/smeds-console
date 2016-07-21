<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.ContractResource" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.ArrayList"%><%@ page import="java.util.HashMap"%><%@ page import="java.util.List"%><%@ page import="java.util.Map"%>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%
  String output = "-4|Unknown error.";

  try {
    ContractResource contractResource  = ConsoleApplicationCore.getInstance().getContractResource();
    Long providerId = Long.valueOf(request.getParameter("providerId"));
    Long recipientId = Long.valueOf(request.getParameter("recipientId"));
    List<Contract> contracts = contractResource.getAllContracts(providerId,recipientId).getPayload().getValues();
    Map<String,String> map = null;
    List<Map> jsonData = new ArrayList<Map>();
    for(Contract contract: contracts){
        map = new HashMap<String,String>();
        map.put("id",contract.getContractId().toString());
        map.put("name",contract.getContractNumber());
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
