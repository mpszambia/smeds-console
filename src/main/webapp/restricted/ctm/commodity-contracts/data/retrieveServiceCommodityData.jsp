<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroServicesResource" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="com.ads.agropay.persistence.views.Service" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/json;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%
    String output = "-4|Unknown error.";

    try {
        Map<String,String> map = null;
        List<Map> jsonData = new ArrayList<Map>();

        Long serviceId = Long.valueOf(request.getParameter("serviceId"));
        //check service catalog
        AgroServicesResource agroServicesResource = ConsoleApplicationCore.getInstance().getAgroServicesResource();
        Service service = agroServicesResource.getById(serviceId).getPayload();
        List<Commodity> commodities = agroServicesResource.getServiceCommodities(serviceId).getPayload().getValues();
        for(Commodity commodity : commodities){
            map = new HashMap<String,String>();
            map.put("id", commodity.getCommodityId().toString());
            map.put("name", commodity.getCommodityName()+" : "+service.getUnitPrice());
            jsonData.add(map);
        }

        output = new Gson().toJson(jsonData);
        output= "0|"+output;

    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);
%>
